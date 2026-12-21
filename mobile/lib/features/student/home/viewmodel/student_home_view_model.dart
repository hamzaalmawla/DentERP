import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/patients.dart';
import '../model/student_home.dart';
import '../model/student_home_repository.dart';
import 'student_home_providers.dart';

/// The student home (ST-02). Read only; each row opens its own screen.
///
/// Loads the schedule, the work cards and the latest notifications at once, then reads the
/// diagnoses the "diagnosis returned" notifications name, then the patients' names.
class StudentHomeViewModel extends AsyncNotifier<StudentHome> {
  @override
  Future<StudentHome> build() async {
    final repository = ref.watch(studentHomeRepositoryProvider);
    final clock = ref.watch(studentHomeClockProvider);
    final schedule = repository.todaySchedule();
    final cards = repository.workCards();
    final notifications = repository.latestNotifications();
    // Waits for all three; the first failure (an `ApiError`) is thrown as it is.
    await Future.wait<Object?>([schedule, cards, notifications]);

    final page = await notifications;
    final diagnoses = await Future.wait([
      for (final id in returnedDiagnosisIds(page.results))
        _diagnosis(repository, id),
    ]);
    final home = buildStudentHome(
      schedule: await schedule,
      cards: await cards,
      diagnoses: diagnoses.nonNulls.toList(),
      notifications: page,
      today: clock(),
    );

    final ids = home.patientIds.toList();
    final patients = await Future.wait([
      for (final id in ids) _patient(repository, id),
    ]);
    return home.withPatients({
      for (final (i, id) in ids.indexed) id: ?patients[i],
    });
  }

  /// The diagnosis now, or null when it is no longer mine (transferred: `not_found`).
  static Future<Diagnosis?> _diagnosis(
    StudentHomeRepository repository,
    int id,
  ) async {
    try {
      return await repository.diagnosis(id);
    } on ApiError catch (e) {
      if (e.code == 'not_found') return null;
      rethrow;
    }
  }

  /// The patient, or null when it cannot be read: the item is shown without a name.
  static Future<Patient?> _patient(
    StudentHomeRepository repository,
    int id,
  ) async {
    try {
      return await repository.patient(id);
    } on ApiError {
      return null;
    }
  }

  /// Loads the home again (pull to refresh, or retry after a failure).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }
}

/// No automatic retry: a failure shows at once with a retry button, and pull to refresh
/// loads again.
final studentHomeViewModelProvider =
    AsyncNotifierProvider.autoDispose<StudentHomeViewModel, StudentHome>(
      StudentHomeViewModel.new,
      retry: _noRetry,
    );

Duration? _noRetry(int retryCount, Object error) => null;
