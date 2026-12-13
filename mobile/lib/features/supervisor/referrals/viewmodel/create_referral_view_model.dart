import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../shared/lookups/lookups_providers.dart';
import '../../../../shared/models/enums.dart';
import '../model/referral_draft.dart';
import '../model/referrals.dart';
import 'referrals_providers.dart';

/// Writing a referral from approved diagnosis [diagnosisId] (SV-05, US-14): choose plan
/// items that are in no open referral, a treatment clinic of their department, the
/// procedure and a note, then send it once.
class CreateReferralViewModel extends AsyncNotifier<ReferralDraft> {
  CreateReferralViewModel(this.diagnosisId);

  final int diagnosisId;

  @override
  Future<ReferralDraft> build() async {
    final previous = state.value;
    final repository = ref.read(referralsRepositoryProvider);
    final diagnosis = repository.diagnosis(diagnosisId);
    final clinics = repository.clinics(type: ClinicType.treatment);
    final sent = repository.referrals(direction: ReferralDirection.outgoing);
    final lookups = ref.read(lookupsProvider.future);
    await Future.wait<Object?>([diagnosis, clinics, sent, lookups]);
    return buildReferralDraft(
      diagnosis: await diagnosis,
      lookups: await lookups,
      clinics: await clinics,
      sent: await sent,
      procedure: previous?.procedure ?? '',
      note: previous?.note ?? '',
    );
  }

  /// Loads the diagnosis again (retry after a failure); the texts typed are kept.
  Future<void> retry() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }

  /// Adds or removes plan item [itemId]; a blocked item is not added.
  void toggle(int itemId) => _update((draft) => draft.toggle(itemId));

  void selectClinic(int? clinicId) =>
      _update((draft) => draft.withClinic(clinicId));

  void setProcedure(String text) =>
      _update((draft) => draft.withProcedure(text));

  void setNote(String text) => _update((draft) => draft.withNote(text));

  /// Sends the referral with one request. Null on success (the draft then holds the
  /// created referral), otherwise the error to show. A second call while one runs, or
  /// after it succeeded, sends nothing. When an item went into another referral
  /// meanwhile, the plan is loaded again, keeping the procedure and note.
  Future<ApiError?> submit() async {
    final draft = state.value;
    if (draft == null || draft.submitting || draft.created != null) return null;
    if (!draft.isApproved) return const ApiError(code: diagnosisNotApproved);
    if (draft.selectedIds.isEmpty) {
      return const ApiError(code: planItemsRequired);
    }
    if (!draft.canSubmit) return const ApiError(code: clinicRequired);
    state = AsyncData(draft.withSubmitting(true));
    try {
      final referral = await ref
          .read(referralsRepositoryProvider)
          .create(draft.toRequest());
      state = AsyncData(draft.withCreated(referral));
      return null;
    } on ApiError catch (error) {
      if (error.code == planItemInOpenReferral) {
        await retry();
      } else {
        state = AsyncData(draft.withSubmitting(false));
      }
      return error;
    }
  }

  void _update(ReferralDraft Function(ReferralDraft draft) change) {
    final draft = state.value;
    if (draft == null || draft.submitting || draft.created != null) return;
    state = AsyncData(change(draft));
  }
}

final createReferralViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<CreateReferralViewModel, ReferralDraft, int>(
      CreateReferralViewModel.new,
      retry: noReferralsRetry,
    );
