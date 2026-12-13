import '../../../../shared/models/clinics.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/referrals.dart';
import 'referrals.dart';

/// Why a plan item cannot be added to the referral being written.
enum PlanItemBlock {
  /// Already in an open referral (BR-04).
  inOpenReferral,

  /// Done or cancelled: only planned items are referred.
  notPlanned,

  /// The items chosen belong to another department; one referral goes to one
  /// department's clinic, so these need a referral of their own.
  otherDepartment,
}

/// One plan item of the diagnosis, named from the lookups, with whether it can be chosen.
class PlanChoice {
  const PlanChoice({
    required this.item,
    required this.treatment,
    required this.department,
    required this.block,
    required this.selected,
  });

  final PlanItem item;

  /// The treatment type's name, or null when the lookups do not have it.
  final String? treatment;
  final String? department;

  /// Null when the item can be chosen.
  final PlanItemBlock? block;
  final bool selected;
}

/// A referral being written from an approved diagnosis (SV-05, US-14): the plan items
/// chosen, the receiving clinic, the procedure and a note.
class ReferralDraft {
  const ReferralDraft({
    required this.diagnosis,
    required this.lookups,
    required this.treatmentClinics,
    required this.openItemIds,
    this.selectedIds = const {},
    this.clinicId,
    this.procedure = '',
    this.note = '',
    this.submitting = false,
    this.created,
  });

  final Diagnosis diagnosis;
  final Lookups lookups;

  /// Every active treatment clinic.
  final List<ClinicWithChairs> treatmentClinics;

  /// The diagnosis' items that are in an open referral now.
  final Set<int> openItemIds;
  final Set<int> selectedIds;
  final int? clinicId;
  final String procedure;
  final String note;

  /// The create request is on its way.
  final bool submitting;

  /// The referral the server created, once it did.
  final Referral? created;

  /// Only the plan items of an approved diagnosis can be referred (BR-04).
  bool get isApproved => diagnosis.status == DiagnosisStatus.approved;

  /// The department of the items chosen, or null while none is.
  int? get departmentId {
    for (final item in diagnosis.planItems) {
      if (selectedIds.contains(item.id)) return item.departmentId;
    }
    return null;
  }

  PlanItemBlock? blockOf(PlanItem item) {
    if (item.status == PlanItemStatus.referred ||
        openItemIds.contains(item.id)) {
      return PlanItemBlock.inOpenReferral;
    }
    if (item.status != PlanItemStatus.planned) return PlanItemBlock.notPlanned;
    final department = departmentId;
    if (department != null && item.departmentId != department) {
      return PlanItemBlock.otherDepartment;
    }
    return null;
  }

  /// The plan items in the diagnosis' order.
  List<PlanChoice> get choices {
    final types = {for (final type in lookups.treatmentTypes) type.id: type};
    final departments = {for (final d in lookups.departments) d.id: d.name};
    return [
      for (final item in diagnosis.planItems)
        PlanChoice(
          item: item,
          treatment: types[item.treatmentTypeId]?.name,
          department: departments[item.departmentId],
          block: selectedIds.contains(item.id) ? null : blockOf(item),
          selected: selectedIds.contains(item.id),
        ),
    ];
  }

  /// The treatment clinics of the chosen items' department, by clinic number; none
  /// while no item is chosen.
  List<ClinicWithChairs> get clinicOptions {
    final department = departmentId;
    if (department == null) return const [];
    return [
      for (final clinic in treatmentClinics)
        if (clinic.departmentId == department) clinic,
    ]..sort(_byNumber);
  }

  bool get canSubmit =>
      isApproved &&
      !submitting &&
      created == null &&
      selectedIds.isNotEmpty &&
      clinicOptions.any((c) => c.id == clinicId);

  /// Adds or removes item [itemId]. A blocked item is not added. A clinic that no longer
  /// fits the department of the items is dropped.
  ReferralDraft toggle(int itemId) {
    final item = diagnosis.planItems.where((i) => i.id == itemId).firstOrNull;
    if (item == null) return this;
    final Set<int> selected;
    if (selectedIds.contains(itemId)) {
      selected = {...selectedIds}..remove(itemId);
    } else if (blockOf(item) == null) {
      selected = {...selectedIds, itemId};
    } else {
      return this;
    }
    return _copy(selectedIds: selected)._keepClinic();
  }

  /// Chooses the receiving clinic; one outside [clinicOptions] is not kept.
  ReferralDraft withClinic(int? id) => _copy(clinicId: id)._keepClinic();

  ReferralDraft withProcedure(String text) => _copy(procedure: text);

  ReferralDraft withNote(String text) => _copy(note: text);

  ReferralDraft withSubmitting(bool value) => _copy(submitting: value);

  ReferralDraft withCreated(Referral referral) =>
      _copy(created: referral, submitting: false);

  /// The create request, in the diagnosis' item order.
  ReferralCreateRequest toRequest() => ReferralCreateRequest(
    diagnosisId: diagnosis.id,
    planItemIds: [
      for (final item in diagnosis.planItems)
        if (selectedIds.contains(item.id)) item.id,
    ],
    toClinicId: clinicId!,
    procedure: procedure.trim(),
    note: note.trim(),
  );

  ReferralDraft _keepClinic() =>
      clinicId == null || clinicOptions.any((c) => c.id == clinicId)
      ? this
      : ReferralDraft(
          diagnosis: diagnosis,
          lookups: lookups,
          treatmentClinics: treatmentClinics,
          openItemIds: openItemIds,
          selectedIds: selectedIds,
          procedure: procedure,
          note: note,
          submitting: submitting,
          created: created,
        );

  ReferralDraft _copy({
    Set<int>? selectedIds,
    int? clinicId,
    String? procedure,
    String? note,
    bool? submitting,
    Referral? created,
  }) => ReferralDraft(
    diagnosis: diagnosis,
    lookups: lookups,
    treatmentClinics: treatmentClinics,
    openItemIds: openItemIds,
    selectedIds: selectedIds ?? this.selectedIds,
    clinicId: clinicId ?? this.clinicId,
    procedure: procedure ?? this.procedure,
    note: note ?? this.note,
    submitting: submitting ?? this.submitting,
    created: created ?? this.created,
  );
}

/// Builds the draft from the diagnosis, the lookups, GET /clinics/ and the sent list:
/// an item is in an open referral when the server marks it referred or when an open
/// referral of this diagnosis holds it.
ReferralDraft buildReferralDraft({
  required Diagnosis diagnosis,
  required Lookups lookups,
  required List<ClinicWithChairs> clinics,
  required List<Referral> sent,
  String procedure = '',
  String note = '',
}) => ReferralDraft(
  diagnosis: diagnosis,
  lookups: lookups,
  treatmentClinics: List.unmodifiable([
    for (final clinic in clinics)
      if (clinic.type == ClinicType.treatment) clinic,
  ]),
  openItemIds: Set.unmodifiable({
    for (final referral in sent)
      if (referral.diagnosisId == diagnosis.id &&
          isOpenReferral(referral.status))
        ...referral.planItemIds,
  }),
  procedure: procedure,
  note: note,
);

/// Clinic numbers in numeric order when both are numbers ("5" before "10"), else as text.
int _byNumber(ClinicWithChairs a, ClinicWithChairs b) {
  final x = int.tryParse(a.number);
  final y = int.tryParse(b.number);
  final byNumber = (x != null && y != null)
      ? x.compareTo(y)
      : a.number.compareTo(b.number);
  return byNumber != 0 ? byNumber : a.id.compareTo(b.id);
}

/// The API's code for a diagnosis that is not approved.
const diagnosisNotApproved = 'diagnosis_not_approved';

/// The API's code for a create without plan items.
const planItemsRequired = 'plan_items_required';

/// The API's code for an item another referral took meanwhile.
const planItemInOpenReferral = 'plan_item_in_open_referral';

/// The app's own code for a create without a receiving clinic; the create button stays
/// disabled until one is chosen, so it is never shown.
const clinicRequired = 'clinic_required';
