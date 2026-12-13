import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/transfer_students_view_model.dart';

/// The student's name in the app's language.
String transferStudentName(AppLocalizations l10n, SeatableStudent student) {
  final name = l10n.localeName == 'en' ? student.nameEn : student.nameAr;
  return name.trim().isEmpty ? student.nameAr : name;
}

/// The students of clinic [clinicId] a patient can be moved to (SV-09), with a search by
/// name or university ID. The student who gives the patient up ([fromStudentId]) is shown
/// but cannot be chosen. Tapping a student closes the screen with that student; going back
/// closes it with null.
class TransferStudentPickerView extends ConsumerStatefulWidget {
  const TransferStudentPickerView({
    super.key,
    required this.clinicId,
    this.fromStudentId,
  });

  final int clinicId;
  final int? fromStudentId;

  @override
  ConsumerState<TransferStudentPickerView> createState() =>
      _TransferStudentPickerViewState();
}

class _TransferStudentPickerViewState
    extends ConsumerState<TransferStudentPickerView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = transferStudentsViewModelProvider(widget.clinicId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.transferChooseStudent)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: TextField(
              key: const ValueKey('transfer.students.search'),
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.transferStudentSearchHint,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (text) => viewModel.search(text).ignore(),
            ),
          ),
          Expanded(
            child: switch (state) {
              AsyncError(:final error) => ErrorState(
                key: const ValueKey('transfer.students.error'),
                message: error is ApiError
                    ? error.localizedMessage(l10n)
                    : l10n.transferStudentsLoadFailed,
                onRetry: () => viewModel.retry().ignore(),
              ),
              AsyncData(:final value) when value.students.isEmpty => EmptyState(
                key: const ValueKey('transfer.students.empty'),
                message: l10n.transferStudentsEmpty,
                icon: Icons.person_search_outlined,
              ),
              AsyncData(:final value) => ListView(
                children: [
                  for (final student in value.students)
                    _StudentTile(
                      student: student,
                      current: student.id == widget.fromStudentId,
                      onTap: () => Navigator.of(context).pop(student),
                    ),
                ],
              ),
              _ => const LoadingState(),
            },
          ),
        ],
      ),
    );
  }
}

class _StudentTile extends StatelessWidget {
  const _StudentTile({
    required this.student,
    required this.current,
    required this.onTap,
  });

  final SeatableStudent student;

  /// The student has the patient now and gives them up: not a choice.
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final universityId = student.universityId;
    final lines = [
      if (universityId != null && universityId.isNotEmpty)
        l10n.transferUniversityId(universityId),
      if (current) l10n.transferCurrentStudentTag,
    ];
    return ListTile(
      key: ValueKey('transfer.student.${student.id}'),
      enabled: !current,
      leading: const Icon(Icons.person_outline),
      title: Text(transferStudentName(l10n, student)),
      subtitle: lines.isEmpty ? null : Text(lines.join(' · ')),
      trailing: current ? null : const Icon(Icons.chevron_right),
      onTap: current ? null : onTap,
    );
  }
}
