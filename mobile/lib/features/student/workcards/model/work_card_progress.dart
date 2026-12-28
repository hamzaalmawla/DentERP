import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/workcards.dart';

/// Done against required for one case type of a card (US-08). The server counts a case as
/// done only when its last step is approved (BR-09); the app shows its numbers as they are.
class CaseTypeProgress {
  const CaseTypeProgress({
    required this.caseTypeId,
    required this.name,
    required this.completed,
    required this.requiredCount,
  });

  final int caseTypeId;

  /// The case type's name from the lookup lists, or null when it is not there.
  final String? name;

  final int completed;
  final int requiredCount;

  /// Every required case is done. A case type with nothing required is never done.
  bool get isDone => requiredCount > 0 && completed >= requiredCount;

  double get fraction => _fraction(completed, requiredCount);
}

/// Between 0 and 1, for a progress bar; 0 when nothing is required, as there is no bar then.
double _fraction(int completed, int requiredCount) =>
    requiredCount <= 0 ? 0 : (completed / requiredCount).clamp(0, 1);

/// One card in the list: its course, term and number, the whole card's count and the count
/// per case type.
class WorkCardSummary {
  const WorkCardSummary({
    required this.id,
    required this.cardNo,
    required this.courseNameAr,
    required this.courseNameEn,
    required this.termName,
    required this.completed,
    required this.requiredCount,
    required this.caseTypes,
  });

  /// Built from the API's [card] and [progress], naming case types from [caseTypes].
  factory WorkCardSummary.from(
    WorkCard card,
    WorkCardProgress progress,
    Map<int, String> caseTypes,
  ) => WorkCardSummary(
    id: card.id,
    cardNo: card.cardNo,
    courseNameAr: card.courseNameAr,
    courseNameEn: card.courseNameEn,
    termName: card.termName,
    completed: progress.completed,
    requiredCount: progress.requiredCount,
    caseTypes: [
      for (final item in progress.items)
        CaseTypeProgress(
          caseTypeId: item.caseTypeId,
          name: caseTypes[item.caseTypeId],
          completed: item.completed,
          requiredCount: item.requiredCount,
        ),
    ],
  );

  final int id;
  final String cardNo;

  /// The course and the term; empty when the server cannot read the name.
  final String courseNameAr;
  final String courseNameEn;
  final String termName;

  final int completed;
  final int requiredCount;
  final List<CaseTypeProgress> caseTypes;

  double get fraction => _fraction(completed, requiredCount);
}

/// A grade a supervisor gave to one approved step.
class StepGrade {
  const StepGrade({required this.order, required this.stepName, required this.grade});

  final int order;

  /// The step's name in the app's language.
  final String stepName;

  /// The number or the code of the grading scheme, as the server sent it.
  final String grade;
}

/// One case of a card: case type, tooth, status, steps approved and the grades (ST-07).
class CaseSummary {
  const CaseSummary({
    required this.id,
    required this.caseTypeId,
    required this.caseTypeName,
    required this.tooth,
    required this.exerciseNo,
    required this.status,
    required this.approvedSteps,
    required this.totalSteps,
    required this.grades,
  });

  /// Built from the API's [detail]; step names in [languageCode] (`ar` or `en`).
  factory CaseSummary.from(CaseDetail detail, Map<int, String> caseTypes, String languageCode) {
    final record = detail.caseRecord;
    final steps = [...detail.steps]..sort((a, b) => a.order.compareTo(b.order));
    return CaseSummary(
      id: record.id,
      caseTypeId: record.caseTypeId,
      caseTypeName: caseTypes[record.caseTypeId],
      tooth: record.tooth,
      exerciseNo: record.exerciseNo,
      status: record.status,
      approvedSteps: steps.where((s) => s.status == StepStatus.approved).length,
      totalSteps: steps.length,
      grades: [
        for (final step in steps.where((s) => s.status == StepStatus.approved))
          if (_gradeOf(step) case final grade?)
            StepGrade(order: step.order, stepName: _nameOf(step, languageCode), grade: grade),
      ],
    );
  }

  final int id;
  final int caseTypeId;
  final String? caseTypeName;
  final int? tooth;
  final int exerciseNo;
  final CaseStatus status;
  final int approvedSteps;
  final int totalSteps;
  final List<StepGrade> grades;

  static String? _gradeOf(CaseStep step) {
    final value = step.gradeValue?.trim() ?? '';
    if (value.isNotEmpty) return value;
    final code = step.gradeCode?.trim() ?? '';
    return code.isNotEmpty ? code : null;
  }

  static String _nameOf(CaseStep step, String languageCode) {
    final preferred = (languageCode == 'en' ? step.nameEn : step.nameAr).trim();
    if (preferred.isNotEmpty) return preferred;
    return (languageCode == 'en' ? step.nameAr : step.nameEn).trim();
  }
}

/// A work card with its cases, for the detail screen.
class WorkCardOverview {
  const WorkCardOverview({required this.summary, required this.cases});

  /// Built from `GET workcards/{id}/`.
  factory WorkCardOverview.from(
    WorkCardDetail detail,
    Map<int, String> caseTypes,
    String languageCode,
  ) => WorkCardOverview(
    summary: WorkCardSummary.from(detail.card, detail.progress, caseTypes),
    cases: [for (final item in detail.cases) CaseSummary.from(item, caseTypes, languageCode)],
  );

  final WorkCardSummary summary;
  final List<CaseSummary> cases;
}

/// The case type names of [lookups] by id; empty when the lookups could not be loaded.
Map<int, String> caseTypeNames(Lookups? lookups) => {
  for (final type in lookups?.caseTypes ?? const <CaseType>[]) type.id: type.name,
};
