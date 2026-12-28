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

  /// GET with HTTP caching: sends [etag] as `If-None-Match` and returns the body with the
  /// answer's ETag, or [ConditionalResult.notModified] when the server answered 304.
  Future<ConditionalResult> getIfChanged(String path, {String? etag}) async {
    try {
      final response = await _dio.get<Object?>(
        path,
        options: Options(
          headers: <String, Object?>{'If-None-Match': ?etag},
          validateStatus: (status) =>
              status != null && ((status >= 200 && status < 300) || status == 304),
        ),
      );
      final notModified = response.statusCode == 304;
      return ConditionalResult(
        data: notModified ? null : response.data,
        etag: response.headers.value('etag'),
        notModified: notModified,
      );
    } on DioException catch (e) {
      throw ApiError.fromDioException(e);
    }
  }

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

  /// POST multipart/form-data: the file [bytes], named [fileName], under [fileField], plus [fields]
  /// (null values left out). Used for POST /media/.
  ///
  /// It is sent as user [onlyAsUser] or not at all: when somebody else is logged in by the
  /// time it leaves, or nobody, it fails with [ApiError.cancelled].
  Future<Object?> postFile(
    String path, {
    required List<int> bytes,
    required String fileName,
    required int onlyAsUser,
    String fileField = 'file',
    Map<String, Object?> fields = const <String, Object?>{},
    Map<String, Object?>? headers,
  }) => _send(() async {
    final form = FormData.fromMap(<String, Object?>{
      for (final field in fields.entries)
        if (field.value != null) field.key: '${field.value}',
      fileField: MultipartFile.fromBytes(bytes, filename: fileName),
    });
    return _dio.post<Object?>(
      path,
      data: form,
      options: Options(headers: headers, extra: <String, Object?>{onlyAsUserKey: onlyAsUser}),
    );
  });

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

/// The answer of [ApiClient.getIfChanged].
class ConditionalResult {
  const ConditionalResult({required this.data, required this.etag, required this.notModified});

  /// The decoded body; null when [notModified].
  final Object? data;

  /// The answer's `ETag` header, when the server sent one.
  final String? etag;

  /// True when the server answered 304: what the app holds for the sent ETag is current.
  final bool notModified;
}
