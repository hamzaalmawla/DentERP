import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/eligible_students_view_model.dart';

/// The student's name in the app's language.
String studentName(AppLocalizations l10n, SeatableStudent student) {
  final name = l10n.localeName == 'en' ? student.nameEn : student.nameAr;
  return name.trim().isEmpty ? student.nameAr : name;
}

/// The students a waiting patient of clinic [clinicId] can be given to (SV-03, BR-05),
/// with a search by name or university ID. Tapping a student closes the screen with that
/// student; going back closes it with null.
class AssignStudentView extends ConsumerStatefulWidget {
  const AssignStudentView({super.key, required this.clinicId});

  final int clinicId;

  @override
  ConsumerState<AssignStudentView> createState() => _AssignStudentViewState();
}

class _AssignStudentViewState extends ConsumerState<AssignStudentView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = eligibleStudentsViewModelProvider(widget.clinicId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.diagnosisQueueChooseStudent)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: TextField(
              key: const ValueKey('diagnosisQueue.search'),
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.diagnosisQueueSearchHint,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (text) => viewModel.search(text).ignore(),
            ),
          ),
          Expanded(
            child: switch (state) {
              AsyncError(:final error) => ErrorState(
                key: const ValueKey('diagnosisQueue.students.error'),
                message: error is ApiError
                    ? error.localizedMessage(l10n)
                    : l10n.diagnosisQueueStudentsLoadFailed,
                onRetry: () => viewModel.retry().ignore(),
              ),
              AsyncData(:final value) when value.students.isEmpty => EmptyState(
                key: const ValueKey('diagnosisQueue.students.empty'),
                message: l10n.diagnosisQueueStudentsEmpty,
                icon: Icons.person_search_outlined,
              ),
              AsyncData(:final value) => ListView(
                children: [
                  for (final student in value.students)
                    _StudentTile(
                      student: student,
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
  const _StudentTile({required this.student, required this.onTap});

  final SeatableStudent student;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final universityId = student.universityId;
    return ListTile(
      key: ValueKey('diagnosisQueue.student.${student.id}'),
      leading: const Icon(Icons.person_outline),
      title: Text(studentName(l10n, student)),
      subtitle: universityId == null || universityId.isEmpty
          ? null
          : Text(l10n.diagnosisQueueUniversityId(universityId)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
