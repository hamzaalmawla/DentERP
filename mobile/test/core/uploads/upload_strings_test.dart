import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/core/db/tables.dart';
import 'package:spu_dental/core/uploads/upload_state_label.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

void main() {
  test('every upload state has its text in Arabic and English', () {
    final ar = lookupAppLocalizations(const Locale('ar'));
    final en = lookupAppLocalizations(const Locale('en'));

    expect(uploadStateLabel(ar, UploadState.pending), 'بانتظار الرفع');
    expect(uploadStateLabel(en, UploadState.pending), 'Waiting to upload');
    for (final state in UploadState.values) {
      expect(uploadStateLabel(ar, state), isNot(uploadStateLabel(en, state)));
    }
  });

  test('the camera permission text exists in both languages', () {
    final ar = lookupAppLocalizations(const Locale('ar'));
    final en = lookupAppLocalizations(const Locale('en'));

    expect(ar.uploadsCameraPermissionDenied, contains('الكاميرا'));
    expect(en.uploadsCameraPermissionDenied, contains('camera'));
  });
}
