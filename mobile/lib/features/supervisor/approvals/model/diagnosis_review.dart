import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/patients.dart';

/// One medical history answer with its question from the lookups.
class HistoryRow {
  const HistoryRow({
    required this.itemId,
    required this.question,
    required this.answer,
    required this.details,
    required this.isAlert,
  });

  final int itemId;

  /// The question, or null when the lookups do not have the item (the view shows its id).
  final String? question;

  /// `yes`, `no` or the text of a text question, as the student answered.
  final String answer;
  final String details;

  /// A yes on an alert question (shown in red; it becomes a medical alert once approved).
  final bool isAlert;
}

/// One soft-tissue site with its name from the lookups.
class SoftTissueRow {
  const SoftTissueRow({
    required this.siteId,
    required this.site,
    required this.isNormal,
    required this.note,
  });

  final int siteId;
  final String? site;
  final bool isNormal;
  final String note;
}

/// One treatment plan item with its treatment type and department names.
class PlanRow {
  const PlanRow({
    required this.item,
    required this.treatment,
    required this.department,
  });

  final PlanItem item;
  final String? treatment;
  final String? department;
}

/// What the supervisor reads before deciding (SV-04): the diagnosis, its patient and the
/// lookups that name its codes, questions, sites and treatments.
class DiagnosisReview {
  const DiagnosisReview({
    required this.diagnosis,
    required this.patient,
    required this.lookups,
  });

  final Diagnosis diagnosis;
  final PatientRecord patient;
  final Lookups lookups;

  /// Only a submitted diagnosis can be approved or returned (US-13).
  bool get canDecide => diagnosis.status == DiagnosisStatus.submitted;

  /// The plan still has items that were not referred (SV-05).
  bool get hasItemsToRefer =>
      diagnosis.planItems.any((i) => i.status == PlanItemStatus.planned);

  /// The answers in the lookups' question order; answers to unknown items come last.
  List<HistoryRow> get history {
    final order = {
      for (final (i, item) in lookups.medicalHistoryItems.indexed) item.id: i,
    };
    final items = {
      for (final item in lookups.medicalHistoryItems) item.id: item,
    };
    final answers = [...diagnosis.medicalHistory]
      ..sort(
        (a, b) =>
            (order[a.itemId] ?? 1 << 30).compareTo(order[b.itemId] ?? 1 << 30),
      );
    return [
      for (final answer in answers)
        HistoryRow(
          itemId: answer.itemId,
          question: items[answer.itemId]?.question,
          answer: answer.answer,
          details: answer.details,
          isAlert:
              (items[answer.itemId]?.isAlert ?? false) &&
              answer.answer == yesAnswer,
        ),
    ];
  }

  /// The marked teeth by number, each with the meanings of its codes in the lookups' order.
  Map<int, List<String>> get markedTeeth {
    final teeth = {for (final f in diagnosis.toothFindings) f.tooth}.toList()..sort();
    return {
      for (final tooth in teeth)
        tooth: [
          for (final code in lookups.toothCodes)
            if (diagnosis.toothFindings.any((f) => f.tooth == tooth && f.codeId == code.id))
              code.meaning,
        ],
    };
  }

  List<SoftTissueRow> get softTissue {
    final sites = {
      for (final site in lookups.softTissueSites) site.id: site.name,
    };
    return [
      for (final finding in diagnosis.softTissueFindings)
        SoftTissueRow(
          siteId: finding.siteId,
          site: sites[finding.siteId],
          isNormal: finding.isNormal,
          note: finding.note,
        ),
    ];
  }

  List<PlanRow> get plan {
    final types = {for (final type in lookups.treatmentTypes) type.id: type};
    final departments = {for (final d in lookups.departments) d.id: d.name};
    return [
      for (final item in diagnosis.planItems)
        PlanRow(
          item: item,
          treatment: types[item.treatmentTypeId]?.name,
          department: departments[item.departmentId],
        ),
    ];
  }
}

/// The yes of a yes / no question, as the API sends it.
const yesAnswer = 'yes';

/// The no of a yes / no question, as the API sends it.
const noAnswer = 'no';

/// A return needs a comment (US-13); blank text does not count.
bool isReturnCommentValid(String comment) => comment.trim().isNotEmpty;
