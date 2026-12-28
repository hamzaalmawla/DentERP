import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/clinics.dart';
import '../model/chair_board.dart';
import 'chairs_now_providers.dart';

/// The clinics a supervisor can open in Chairs now and the one chosen.
class ChairsNowChoice {
  const ChairsNowChoice({required this.clinics, this.clinicId});

  /// The diagnosis and treatment clinics, by number.
  final List<MyClinic> clinics;

  /// The chosen clinic, the first one at first; null only when there is none.
  final int? clinicId;
}

/// Chooses the clinic of the chair table (SV-15). The table itself is
/// [chairBoardViewModelProvider]'s, one per clinic.
class ChairsNowViewModel extends AsyncNotifier<ChairsNowChoice> {
  @override
  Future<ChairsNowChoice> build() async {
    final previous = state.value;
    final clinics = List<MyClinic>.unmodifiable(
      seatClinics(await ref.read(chairsNowRepositoryProvider).clinics()),
    );
    // A reload keeps the clinic the supervisor chose.
    final kept = clinics.any((c) => c.id == previous?.clinicId)
        ? previous!.clinicId
        : clinics.firstOrNull?.id;
    return ChairsNowChoice(clinics: clinics, clinicId: kept);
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

  /// Shows clinic [clinicId] (one not offered is ignored).
  void selectClinic(int clinicId) {
    final choice = state.value;
    if (choice == null || !choice.clinics.any((c) => c.id == clinicId)) return;
    state = AsyncData(
      ChairsNowChoice(clinics: choice.clinics, clinicId: clinicId),
    );
  }
}

final chairsNowViewModelProvider =
    AsyncNotifierProvider.autoDispose<ChairsNowViewModel, ChairsNowChoice>(
      ChairsNowViewModel.new,
      retry: noChairsNowRetry,
    );
