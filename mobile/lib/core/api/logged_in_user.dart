import 'dart:convert';

/// The id of the user [accessToken] belongs to (its `user_id` claim), or null when there is
/// none to read. It needs no network, so drafts and images on a shared phone are matched to
/// their own user offline too. The token is not verified: it only picks what the phone shows
/// and sends, and the server checks it on every request.
int? userIdOfToken(String? accessToken) {
  final parts = accessToken?.split('.');
  if (parts == null || parts.length != 3) return null;
  try {
    final claims = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
    );
    return claims is Map ? int.tryParse('${claims['user_id']}') : null;
  } on FormatException {
    return null;
  }
}
