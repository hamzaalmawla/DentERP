import 'package:dio/dio.dart';

import 'auth_session_events.dart';
import 'token_store.dart';

/// Gets a new token pair with `POST auth/refresh/` (docs/openapi.yaml, `auth_refresh_create`).
///
/// Only one refresh runs at a time: every caller during a refresh gets the same result, so an
/// expired token is refreshed once however many requests failed with it.
class TokenRefresher {
  TokenRefresher({required this._dio, required this._tokenStore, required this._sessionEvents});

  /// Relative to the base URL (`.../api/v1/`).
  static const String refreshPath = 'auth/refresh/';

  final Dio _dio;
  final TokenStore _tokenStore;
  final AuthSessionEvents _sessionEvents;
  Future<AuthTokens?>? _inFlight;

  /// The refresh running now, or null. Requests wait for it before they leave.
  Future<AuthTokens?>? get pending => _inFlight;

  /// The new tokens, or null when the server refused the refresh token: the tokens are then
  /// cleared and [AuthSessionEvents.loggedOut] fires. Throws the [DioException] when the
  /// server could not be reached, keeping the tokens (a weak network is not a log out).
  ///
  /// When the user logged out meanwhile, or another one logged in, the answer is of no use:
  /// it is dropped, whatever is stored now stays, and the result is null.
  Future<AuthTokens?> refresh() {
    return _inFlight ??= _refresh().whenComplete(() => _inFlight = null);
  }

  Future<AuthTokens?> _refresh() async {
    final tokens = await _tokenStore.read();
    if (tokens == null) return null;

    // A separate dio without the app's interceptors, so the refresh call is never itself
    // queued or refreshed. It shares the main client's adapter and base URL.
    final refreshDio = Dio(
      BaseOptions(
        baseUrl: _dio.options.baseUrl,
        connectTimeout: _dio.options.connectTimeout,
        receiveTimeout: _dio.options.receiveTimeout,
        contentType: Headers.jsonContentType,
      ),
    )..httpClientAdapter = _dio.httpClientAdapter;

    try {
      final response = await refreshDio.post<Object?>(
        refreshPath,
        data: <String, Object?>{'refresh': tokens.refresh},
      );
      final body = response.data;
      if (body is Map && body['access'] is String && body['refresh'] is String) {
        final fresh = AuthTokens(
          access: body['access'] as String,
          refresh: body['refresh'] as String,
        );
        if (await _tokenStore.read() != tokens) return null;
        await _tokenStore.save(fresh);
        return fresh;
      }
    } on DioException catch (e) {
      if (e.response == null) rethrow;
    }
    if (await _tokenStore.read() != tokens) return null;
    await _tokenStore.clear();
    _sessionEvents.emitLoggedOut();
    return null;
  }
}
