import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/referrals.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/referral_candidates_view_model.dart';

/// The student's name in the app's language.
String candidateName(AppLocalizations l10n, Candidate candidate) {
  final name = l10n.localeName == 'en' ? candidate.nameEn : candidate.nameAr;
  return name.trim().isEmpty ? candidate.nameAr : name;
}

/// The students an accepted referral can be given to (SV-06, US-15, BR-05): only those
/// the server lists as eligible, each with their progress on the course's work card.
/// Tapping one asks for confirmation and assigns; the screen then closes with true.
class AssignReferralView extends ConsumerWidget {
  const AssignReferralView({super.key, required this.referralId});

  final int referralId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = referralCandidatesViewModelProvider(referralId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.referralsChooseStudent)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('referrals.candidates.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.referralsCandidatesLoadFailed,
          onRetry: viewModel.retry,
        ),
        AsyncData(:final value) when value.candidates.isEmpty => EmptyState(
          key: const ValueKey('referrals.candidates.empty'),
          message: l10n.referralsCandidatesEmpty,
          icon: Icons.person_search_outlined,
        ),
        AsyncData(:final value) => ListView(
          children: [
            for (final candidate in value.candidates)
              _CandidateTile(
                candidate: candidate,
                assigning: value.assigningId == candidate.studentId,
                busy: value.assigningId != null || value.assigned != null,
                onTap: () => _assign(context, viewModel, candidate).ignore(),
              ),
          ],
        ),
        _ => const LoadingState(),
      },
    );
  }

  Future<void> _assign(
    BuildContext context,
    ReferralCandidatesViewModel viewModel,
    Candidate candidate,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.referralsAssignConfirmTitle,
      message: l10n.referralsAssignConfirmMessage(
        candidateName(l10n, candidate),
      ),
      confirmLabel: l10n.referralsAssign,
    );
    if (!confirmed || !context.mounted) return;
    final error = await viewModel.assign(candidate.studentId);
    if (!context.mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.localizedMessage(l10n))));
    }
  }
}

class _CandidateTile extends StatelessWidget {
  const _CandidateTile({
    required this.candidate,
    required this.assigning,
    required this.busy,
    required this.onTap,
  });

  final Candidate candidate;
  final bool assigning;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final universityId = candidate.universityId;
    final required = candidate.requiredCount;
    final progress = required <= 0
        ? 0.0
        : (candidate.completedCount / required).clamp(0.0, 1.0);
    return ListTile(
      key: ValueKey('referrals.candidate.${candidate.studentId}'),
      leading: const Icon(Icons.person_outline),
      title: Text(candidateName(l10n, candidate)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (universityId != null && universityId.isNotEmpty)
            Text(l10n.referralsUniversityId(universityId)),
          Text(l10n.referralsProgress(candidate.completedCount, required)),
          Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
            child: LinearProgressIndicator(value: progress),
          ),
        ],
      ),
      trailing: assigning
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.chevron_right),
      enabled: !busy,
      onTap: onTap,
    );
  }
}
