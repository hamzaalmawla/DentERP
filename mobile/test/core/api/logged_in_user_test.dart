import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/logged_in_user.dart';

import 'test_tokens.dart';

void main() {
  group('the user of a token', () {
    test('is its user_id claim', () {
      expect(userIdOfToken(tokensOf(42).access), 42);
    });

    test('is unknown for anything else', () {
      for (final token in [null, '', 'a', 'a.b.c', 'a.!!.c']) {
        expect(userIdOfToken(token), isNull, reason: '$token');
      }
    });
  });
}
