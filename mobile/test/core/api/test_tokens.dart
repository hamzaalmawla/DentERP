import 'dart:convert';

import 'package:spu_dental/core/api/token_store.dart';

/// Tokens of user [userId], as the API issues them (the claim is a text). [version] makes
/// another pair of the same user, as a refresh does.
AuthTokens tokensOf(int userId, {int version = 1}) {
  String part(Map<String, Object?> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return AuthTokens(
    access: '${part({'alg': 'HS256'})}.${part({'user_id': '$userId', 'v': version})}.x',
    refresh: 'refresh-$userId-$version',
  );
}
