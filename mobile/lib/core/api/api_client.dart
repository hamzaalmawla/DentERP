import 'package:dio/dio.dart';

import 'api_error.dart';
import 'api_interceptors.dart';
import 'auth_session_events.dart';
import 'token_refresher.dart';
import 'token_store.dart';

/// Builds the one dio the app uses: base URL, timeouts, the header interceptor and the
/// token refresh interceptor. Only `lib/core/api/` touches dio; repositories use [ApiClient].
Dio createApiDio({
  required String baseUrl,
  required TokenStore tokenStore,
  required AuthSessionEvents sessionEvents,
  required String? Function() activeRole,
  required String Function() language,
  HttpClientAdapter? adapter,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;

  final refresher = TokenRefresher(dio: dio, tokenStore: tokenStore, sessionEvents: sessionEvents);
  dio.interceptors.addAll([
    ApiHeadersInterceptor(
      tokenStore: tokenStore,
      refresher: refresher,
      activeRole: activeRole,
      language: language,
    ),
    TokenRefreshInterceptor(dio: dio, tokenStore: tokenStore, refresher: refresher),
  ]);
  return dio;
}

/// The API as repositories see it: JSON in, decoded JSON out, and every failure thrown as
/// an [ApiError]. Paths are relative to the base URL and have no leading slash
/// (`'patients/'`, not `'/patients/'`).
class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<Object?> get(String path, {Map<String, Object?>? query}) =>
      _send(() => _dio.get<Object?>(path, queryParameters: query));

  /// [authenticated] false sends no access token (login).
  Future<Object?> post(
    String path, {
    Object? data,
    Map<String, Object?>? query,
    Map<String, Object?>? headers,
    bool authenticated = true,
  }) => _send(
    () => _dio.post<Object?>(
      path,
      data: data,
      queryParameters: query,
      options: _options(headers, authenticated),
    ),
  );

  Future<Object?> patch(String path, {Object? data, Map<String, Object?>? headers}) =>
      _send(() => _dio.patch<Object?>(path, data: data, options: _options(headers, true)));

  Future<Object?> put(String path, {Object? data, Map<String, Object?>? headers}) =>
      _send(() => _dio.put<Object?>(path, data: data, options: _options(headers, true)));

  Future<Object?> delete(String path, {Object? data}) =>
      _send(() => _dio.delete<Object?>(path, data: data));

  Options _options(Map<String, Object?>? headers, bool authenticated) =>
      Options(headers: headers, extra: <String, Object?>{skipAuthKey: !authenticated});

  Future<Object?> _send(Future<Response<Object?>> Function() request) async {
    try {
      return (await request()).data;
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }
}
