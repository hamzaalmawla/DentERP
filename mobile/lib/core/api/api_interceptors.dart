import 'package:dio/dio.dart';

import 'logged_in_user.dart';
import 'token_refresher.dart';
import 'token_store.dart';

/// `RequestOptions.extra` key: true on a request sent without the access token (login).
const String skipAuthKey = 'spu.skipAuth';

/// `RequestOptions.extra` key: true on a request replayed after a refresh.
const String replayedKey = 'spu.replayed';

/// `RequestOptions.extra` key: the id of the only user the request may be sent as.
const String onlyAsUserKey = 'spu.onlyAsUser';

/// The header naming the role in use, for a user with several roles (docs/openapi.yaml,
/// `jwtAuth`).
const String activeRoleHeader = 'X-Active-Role';

/// Adds `Authorization: Bearer <access>`, `X-Active-Role` and `Accept-Language` to every
/// request (design section 7). While a token refresh runs, new requests wait for it, so they
/// leave with the new token. A request bound to a user ([onlyAsUserKey]) is cancelled when the
/// token it would leave with is not theirs.
class ApiHeadersInterceptor extends Interceptor {
  ApiHeadersInterceptor({
    required this._tokenStore,
    required this._refresher,
    required this._activeRole,
    required this._language,
  });

  final TokenStore _tokenStore;
  final TokenRefresher _refresher;
  final String? Function() _activeRole;
  final String Function() _language;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final pending = _refresher.pending;
    if (pending != null) {
      // Wait for the refresh; if it fails, the request goes on and fails with a 401.
      await pending.catchError((Object _) => null);
    }

    options.headers.remove('Authorization');
    if (options.extra[skipAuthKey] != true) {
      final tokens = await _tokenStore.read();
      final onlyAs = options.extra[onlyAsUserKey];
      if (onlyAs != null && userIdOfToken(tokens?.access) != onlyAs) {
        handler.reject(
          DioException.requestCancelled(requestOptions: options, reason: 'another user'),
        );
        return;
      }
      if (tokens != null) options.headers['Authorization'] = 'Bearer ${tokens.access}';
    }

    final role = _activeRole();
    if (role != null && role.isNotEmpty) {
      options.headers[activeRoleHeader] = role;
    } else {
      options.headers.remove(activeRoleHeader);
    }
    options.headers['Accept-Language'] = _language();
    handler.next(options);
  }
}

/// On a 401 to a request sent with an access token, refreshes the token once and replays
/// the request. Requests that failed with the same expired token share that one refresh and
/// are all replayed. When the refresh token is refused, the request fails and the session
/// ends (see [TokenRefresher.refresh]). A request is never replayed as another user: when
/// somebody else logged in meanwhile, it fails.
class TokenRefreshInterceptor extends Interceptor {
  TokenRefreshInterceptor({
    required this._dio,
    required this._tokenStore,
    required this._refresher,
  });

  final Dio _dio;
  final TokenStore _tokenStore;
  final TokenRefresher _refresher;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final sent = options.headers['Authorization'];
    if (err.response?.statusCode != 401 ||
        sent is! String ||
        !sent.startsWith('Bearer ') ||
        options.extra[skipAuthKey] == true ||
        options.extra[replayedKey] == true) {
      handler.next(err);
      return;
    }

    final AuthTokens? tokens;
    try {
      final current = await _tokenStore.read();
      if (current == null) {
        handler.next(err); // already logged out
        return;
      }
      final sentAccess = sent.substring('Bearer '.length);
      if (userIdOfToken(current.access) != userIdOfToken(sentAccess)) {
        handler.next(err); // somebody else is logged in now
        return;
      }
      // Another request already refreshed the token: replay with it, no second refresh.
      tokens = current.access == sentAccess ? await _refresher.refresh() : current;
    } on DioException catch (e) {
      handler.next(
        DioException(requestOptions: options, type: e.type, error: e.error, message: e.message),
      );
      return;
    }
    if (tokens == null) {
      handler.next(err);
      return;
    }

    try {
      final response = await _dio.fetch<Object?>(
        options.copyWith(
          // A multipart body can be sent only once; the replay sends a copy.
          data: options.data is FormData ? (options.data as FormData).clone() : options.data,
          extra: <String, dynamic>{...options.extra, replayedKey: true},
        ),
      );
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
