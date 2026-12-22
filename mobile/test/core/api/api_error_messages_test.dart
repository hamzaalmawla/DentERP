import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/api_error_messages.dart';
import 'package:spu_dental/l10n/app_localizations.dart';

/// The error codes named in docs/openapi.yaml and docs/contracts.md (P2.1b).
const List<String> documentedCodes = <String>[
  'account_locked',
  'attendance_in_future',
  'case_exists',
  'case_not_open',
  'category_required',
  'chair_busy',
  'chair_full',
  'chair_has_blocking_ticket',
  'chair_not_busy',
  'chair_not_in_clinic',
  'chair_out_of_service',
  'chair_taken',
  'check_twice',
  'checklist_item_not_found',
  'clinic_department_mismatch',
  'clinic_not_found',
  'clinic_not_treatment',
  'comment_required',
  'course_not_in_clinic',
  'date_range_invalid',
  'day_in_past',
  'diagnosis_in_progress',
  'diagnosis_locked',
  'diagnosis_not_approved',
  'fault_category_not_found',
  'file_empty',
  'file_too_large',
  'full_name_required',
  'idempotency_key_reused',
  'invalid_credentials',
  'invalid_distribution',
  'invalid_grade',
  'media_already_attached',
  'media_wrong_patient',
  'no_role',
  'no_session_now',
  'no_work_card',
  'not_a_student',
  'not_an_admin',
  'not_enrolled',
  'not_found',
  'own_work',
  'password_invalid',
  'password_unchanged',
  'patient_not_assigned',
  'permission_denied',
  'plan_item_in_open_referral',
  'plan_item_not_in_diagnosis',
  'plan_item_status',
  'plan_items_required',
  'reason_required',
  'referral_not_in_treatment',
  'referral_status',
  'round_exists',
  'sections_missing',
  'session_not_in_clinic',
  'step_locked',
  'step_media_required',
  'step_out_of_order',
  'steps_not_approved',
  'student_already_seated',
  'student_not_eligible',
  'student_twice',
  'students_count',
  'study_year_invalid',
  'supervisor_not_in_scope',
  'taken_at_in_future',
  'token_invalid',
  'university_id_required',
  'unsupported_file_type',
  'user_deactivated',
  'username_invalid',
  'username_taken',
  'wrong_password',
];

/// Framework (DRF, simplejwt) and transport codes the client itself can produce.
const List<String> clientCodes = <String>[
  'validation_error',
  'not_implemented',
  'not_authenticated',
  'authentication_failed',
  'token_not_valid',
  'throttled',
  ApiError.networkError,
  ApiError.timeout,
  ApiError.serverError,
  ApiError.cancelled,
];

/// Codes a student can get from the diagnosis wizard (P2.4f).
const List<String> diagnosisWizardCodes = <String>[
  'not_in_diagnosis_queue',
  'diagnosis_status',
  'duplicate_entry',
];

String _camel(String code) =>
    code.split('_').map((part) => part[0].toUpperCase() + part.substring(1)).join();

void main() {
  final ar = lookupAppLocalizations(const Locale('ar'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('every documented and client code has a message', () {
    for (final code in [...documentedCodes, ...clientCodes, ...diagnosisWizardCodes]) {
      expect(apiErrorMessages.containsKey(code), isTrue, reason: code);
    }
  });

  test('every known code maps to an Arabic and an English message', () {
    final arabic = RegExp('[؀-ۿ]');
    for (final code in apiErrorMessages.keys) {
      final arMessage = apiErrorMessageFor(ar, code);
      final enMessage = apiErrorMessageFor(en, code);
      expect(arMessage, isNotEmpty, reason: code);
      expect(enMessage, isNotEmpty, reason: code);
      expect(arabic.hasMatch(arMessage), isTrue, reason: '$code: $arMessage');
      expect(arabic.hasMatch(enMessage), isFalse, reason: '$code: $enMessage');
      expect(arMessage, isNot(ar.apiErrorGeneric), reason: code);
      expect(enMessage, isNot(en.apiErrorGeneric), reason: code);
    }
  });

  test('an unknown code maps to the generic message', () {
    expect(apiErrorMessageFor(ar, 'no_such_code'), ar.apiErrorGeneric);
    expect(apiErrorMessageFor(en, 'no_such_code'), en.apiErrorGeneric);
    expect(apiErrorMessageFor(en, ApiError.unknown), en.apiErrorGeneric);
    expect(ar.apiErrorGeneric, isNot(en.apiErrorGeneric));
  });

  test('an ApiError shows the message of its code', () {
    const error = ApiError(code: 'step_out_of_order', message: 'server text');
    expect(error.localizedMessage(en), en.apiErrorStepOutOfOrder);
    expect(error.localizedMessage(ar), ar.apiErrorStepOutOfOrder);
  });

  test('the ARB fragments hold exactly the mapped codes, named apiError<Code>', () {
    final expected = {
      'apiErrorGeneric',
      for (final code in apiErrorMessages.keys) 'apiError${_camel(code)}',
    };
    for (final lang in ['ar', 'en']) {
      final arb = jsonDecode(
        File('l10n/core/api/api_$lang.arb').readAsStringSync(),
      ) as Map<String, Object?>;
      expect(arb.keys.where((k) => !k.startsWith('@')).toSet(), expected, reason: lang);
    }
  });
}
