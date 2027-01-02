// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import '../grading/grading_scheme.dart';
import 'enums.dart';
import 'json_config.dart';

part 'lookups.freezed.dart';
part 'lookups.g.dart';

/// `Lookups`: GET /lookups/.
@freezed
abstract class Lookups with _$Lookups {
  const Lookups._();

  @apiJson
  const factory Lookups({
    required int version,
    required List<NamedItem> departments,
    required List<CaseType> caseTypes,
    required List<TreatmentType> treatmentTypes,
    required List<ToothCode> toothCodes,
    required List<MedicalHistoryItem> medicalHistoryItems,
    required List<SoftTissueSite> softTissueSites,
    required List<IndexDefinition> indexDefinitions,
    required List<NamedItem> checklistItems,
    required List<FaultCategory> faultCategories,
    required List<Session> sessions,
    required LookupSettings settings,

    /// P1.15: every active grading scheme (ADR-DS9AA4EBQNDGB). Required in the JSON, so a
    /// cache from before it fails to parse and is fetched again; empty by default in code.
    @JsonKey(required: true, disallowNullValue: true)
    @Default(<GradingScheme>[])
    List<GradingScheme> gradingSchemes,
  }) = _Lookups;

  factory Lookups.fromJson(Map<String, dynamic> json) =>
      _$LookupsFromJson(json);

  /// The scheme a step names by `grading_scheme_id`, or null when it is not (or no longer)
  /// active.
  GradingScheme? gradingScheme(int id) {
    for (final scheme in gradingSchemes) {
      if (scheme.id == id) return scheme;
    }
    return null;
  }
}

/// `NamedItem`: A department or checklist item.
@freezed
abstract class NamedItem with _$NamedItem {
  @apiJson
  const factory NamedItem({required int id, required String name}) = _NamedItem;

  factory NamedItem.fromJson(Map<String, dynamic> json) =>
      _$NamedItemFromJson(json);
}

/// `SoftTissueSite`: An area of the mouth on form F1.
@freezed
abstract class SoftTissueSite with _$SoftTissueSite {
  @apiJson
  const factory SoftTissueSite({
    required int id,
    required String name,

    /// Where it is on the 3D mouth.
    @JsonKey(unknownEnumValue: MouthArea.unknown) required MouthArea area,
  }) = _SoftTissueSite;

  factory SoftTissueSite.fromJson(Map<String, dynamic> json) => _$SoftTissueSiteFromJson(json);
}

/// `CaseType`.
@freezed
abstract class CaseType with _$CaseType {
  @apiJson
  const factory CaseType({
    required int id,
    required String name,
    @JsonKey(unknownEnumValue: CaseKind.unknown) required CaseKind kind,
  }) = _CaseType;

  factory CaseType.fromJson(Map<String, dynamic> json) =>
      _$CaseTypeFromJson(json);
}

/// `TreatmentType`.
@freezed
abstract class TreatmentType with _$TreatmentType {
  @apiJson
  const factory TreatmentType({
    required int id,
    required String name,
    required int departmentId,
    required int caseTypeId,
  }) = _TreatmentType;

  factory TreatmentType.fromJson(Map<String, dynamic> json) =>
      _$TreatmentTypeFromJson(json);
}

/// `ToothCode`.
@freezed
abstract class ToothCode with _$ToothCode {
  @apiJson
  const factory ToothCode({
    required int id,
    required String letter,
    required String meaning,
    required String color,
  }) = _ToothCode;

  factory ToothCode.fromJson(Map<String, dynamic> json) =>
      _$ToothCodeFromJson(json);
}

/// `MedicalHistoryItem`.
@freezed
abstract class MedicalHistoryItem with _$MedicalHistoryItem {
  @apiJson
  const factory MedicalHistoryItem({
    required int id,
    required String question,
    @JsonKey(unknownEnumValue: AnswerType.unknown)
    required AnswerType answerType,
    required bool isAlert,
  }) = _MedicalHistoryItem;

  factory MedicalHistoryItem.fromJson(Map<String, dynamic> json) =>
      _$MedicalHistoryItemFromJson(json);
}

/// `IndexDefinition`.
@freezed
abstract class IndexDefinition with _$IndexDefinition {
  @apiJson
  const factory IndexDefinition({
    required int id,
    @JsonKey(unknownEnumValue: IndexKind.unknown) required IndexKind kind,
    required int tooth,
    @JsonKey(unknownEnumValue: Surface.unknown) required Surface surface,
    required int minScore,
    required int maxScore,
  }) = _IndexDefinition;

  factory IndexDefinition.fromJson(Map<String, dynamic> json) =>
      _$IndexDefinitionFromJson(json);
}

/// `FaultCategory`.
@freezed
abstract class FaultCategory with _$FaultCategory {
  @apiJson
  const factory FaultCategory({
    required int id,
    required String name,
    required bool blocksChair,
  }) = _FaultCategory;

  factory FaultCategory.fromJson(Map<String, dynamic> json) =>
      _$FaultCategoryFromJson(json);
}

/// `Session`.
@freezed
abstract class Session with _$Session {
  @apiJson
  const factory Session({
    required int id,
    required String name,
    required String startTime,
    required String endTime,
    required int? clinicId,
    @JsonKey(unknownEnumValue: ClinicType.unknown)
    required ClinicType? clinicType,
  }) = _Session;

  factory Session.fromJson(Map<String, dynamic> json) =>
      _$SessionFromJson(json);
}

/// `LookupSettings`.
@freezed
abstract class LookupSettings with _$LookupSettings {
  @apiJson
  const factory LookupSettings({
    required int? photoMaxMb,
    required String? roundMorningStart,
    required String? roundMorningEnd,
    required String? roundAfternoonStart,
    required String? roundAfternoonEnd,
  }) = _LookupSettings;

  factory LookupSettings.fromJson(Map<String, dynamic> json) =>
      _$LookupSettingsFromJson(json);
}
