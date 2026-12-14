import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/clinics.dart';
import '../model/clinic_grid.dart';
import 'clinic_today_providers.dart';

/// What the Clinic today screen shows: the clinics to choose from, the chosen clinic and
/// the chosen day.
class ClinicTodayChoice {
  const ClinicTodayChoice({
    required this.clinics,
    required this.day,
    required this.today,
    this.clinicId,
  });

  /// The diagnosis and treatment clinics, by number.
  final List<ClinicWithChairs> clinics;

  /// The chosen clinic; null until chosen (chosen at once when there is only one).
  final int? clinicId;

  /// The chosen date (no time).
  final DateTime day;

  /// Today's date on the phone (no time).
  final DateTime today;

  bool get isToday => day == today;

  ClinicTodayChoice copyWith({int? Function()? clinicId, DateTime? day}) =>
      ClinicTodayChoice(
        clinics: clinics,
        clinicId: clinicId != null ? clinicId() : this.clinicId,
        day: day ?? this.day,
        today: today,
      );
}

/// Chooses the clinic and day of the grid (SV-11). The grid itself is
/// [clinicDayViewModelProvider]'s, one per clinic and day.
class ClinicTodayViewModel extends AsyncNotifier<ClinicTodayChoice> {
  @override
  Future<ClinicTodayChoice> build() async {
    final previous = state.value;
    final today = dateOnly(ref.read(clinicTodayClockProvider)());
    final clinics = List<ClinicWithChairs>.unmodifiable(
      gridClinics(await ref.read(clinicTodayRepositoryProvider).clinics()),
    );
    // A reload keeps the clinic and day the supervisor chose.
    final kept = clinics.any((c) => c.id == previous?.clinicId)
        ? previous!.clinicId
        : clinics.length == 1
        ? clinics.single.id
        : null;
    return ClinicTodayChoice(
      clinics: clinics,
      clinicId: kept,
      day: previous?.day ?? today,
      today: today,
    );
  }

  /// Loads the clinics again (retry).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }

  /// Shows clinic [clinicId].
  void selectClinic(int clinicId) => _edit(
    (choice) => choice.clinics.any((c) => c.id == clinicId)
        ? choice.copyWith(clinicId: () => clinicId)
        : choice,
  );

  /// Shows [day].
  void selectDay(DateTime day) =>
      _edit((choice) => choice.copyWith(day: dateOnly(day)));

  /// Shows the day [days] after the chosen one (before it when negative).
  void shiftDay(int days) => _edit(
    (choice) => choice.copyWith(
      day: DateTime(choice.day.year, choice.day.month, choice.day.day + days),
    ),
  );

  void _edit(ClinicTodayChoice Function(ClinicTodayChoice choice) change) {
    final choice = state.value;
    if (choice == null) return;
    state = AsyncData(change(choice));
  }
}

final clinicTodayViewModelProvider =
    AsyncNotifierProvider.autoDispose<ClinicTodayViewModel, ClinicTodayChoice>(
      ClinicTodayViewModel.new,
      retry: noClinicTodayRetry,
    );
