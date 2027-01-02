// The enums of docs/openapi.yaml. Each has an `unknown` value: a field annotated with
// `@JsonKey(unknownEnumValue: X.unknown)` reads a value added on the server later as `unknown`
// instead of failing. `json` is the value on the wire.

import 'package:freezed_annotation/freezed_annotation.dart';

/// `AnswerTypeEnum`.
@JsonEnum(valueField: 'json')
enum AnswerType {
  yesNo('yes_no'),
  yesNoDetails('yes_no_details'),
  text('text'),
  unknown('unknown');

  const AnswerType(this.json);

  final String json;
}

/// `ApprovalItemTypeEnum`.
@JsonEnum(valueField: 'json')
enum ApprovalItemType {
  diagnosis('diagnosis'),
  step('step'),
  unknown('unknown');

  const ApprovalItemType(this.json);

  final String json;
}

/// `PurposeEnum`.
@JsonEnum(valueField: 'json')
enum AssignmentPurpose {
  diagnosis('diagnosis'),
  treatment('treatment'),
  unknown('unknown');

  const AssignmentPurpose(this.json);

  final String json;
}

/// `CaseKindEnum`.
@JsonEnum(valueField: 'json')
enum CaseKind {
  clinical('clinical'),
  lab('lab'),
  unknown('unknown');

  const CaseKind(this.json);

  final String json;
}

/// `CaseStatusEnum`.
@JsonEnum(valueField: 'json')
enum CaseStatus {
  open('open'),
  completed('completed'),
  cancelled('cancelled'),
  unknown('unknown');

  const CaseStatus(this.json);

  final String json;
}

/// `StateEnum`.
@JsonEnum(valueField: 'json')
enum ChairState {
  outOfService('out_of_service'),
  busy('busy'),
  reserved('reserved'),
  available('available'),
  unknown('unknown');

  const ChairState(this.json);

  final String json;
}

/// `ChairStatusEnum`.
@JsonEnum(valueField: 'json')
enum ChairStatus {
  inService('in_service'),
  outOfService('out_of_service'),
  unknown('unknown');

  const ChairStatus(this.json);

  final String json;
}

/// `ClinicTypeEnum`.
@JsonEnum(valueField: 'json')
enum ClinicType {
  diagnosis('diagnosis'),
  treatment('treatment'),
  lab('lab'),
  unknown('unknown');

  const ClinicType(this.json);

  final String json;
}

/// `PlatformEnum`.
@JsonEnum(valueField: 'json')
enum DevicePlatform {
  android('android'),
  ios('ios'),
  web('web'),
  unknown('unknown');

  const DevicePlatform(this.json);

  final String json;
}

/// `DiagnosisStatusEnum`.
@JsonEnum(valueField: 'json')
enum DiagnosisStatus {
  draft('draft'),
  submitted('submitted'),
  approved('approved'),
  returned('returned'),
  unknown('unknown');

  const DiagnosisStatus(this.json);

  final String json;
}

/// `EndReasonEnum`.
@JsonEnum(valueField: 'json')
enum EndReason {
  freed('freed'),
  sessionEnd('session_end'),
  unknown('unknown');

  const EndReason(this.json);

  final String json;
}

/// `IndexKindEnum`.
@JsonEnum(valueField: 'json')
enum IndexKind {
  calculus('calculus'),
  plaque('plaque'),
  unknown('unknown');

  const IndexKind(this.json);

  final String json;
}

/// `MediaKindEnum`.
@JsonEnum(valueField: 'json')
enum MediaKind {
  photo('photo'),
  xray('xray'),
  unknown('unknown');

  const MediaKind(this.json);

  final String json;
}

/// `OwnerKindEnum`.
@JsonEnum(valueField: 'json')
enum OwnerKind {
  diagnosis('diagnosis'),
  caseRecord('case'),
  step('step'),
  ticket('ticket'),
  unknown('unknown');

  const OwnerKind(this.json);

  final String json;
}

/// `PlanItemStatusEnum`.
@JsonEnum(valueField: 'json')
enum PlanItemStatus {
  planned('planned'),
  referred('referred'),
  done('done'),
  cancelled('cancelled'),
  unknown('unknown');

  const PlanItemStatus(this.json);

  final String json;
}

/// `QueueEntryStatusEnum`.
@JsonEnum(valueField: 'json')
enum QueueEntryStatus {
  waiting('waiting'),
  assigned('assigned'),
  done('done'),
  cancelled('cancelled'),
  unknown('unknown');

  const QueueEntryStatus(this.json);

  final String json;
}

/// `ReferralStatusEnum`.
@JsonEnum(valueField: 'json')
enum ReferralStatus {
  sent('sent'),
  accepted('accepted'),
  rejected('rejected'),
  assigned('assigned'),
  inTreatment('in_treatment'),
  completed('completed'),
  unknown('unknown');

  const ReferralStatus(this.json);

  final String json;
}

/// `RoleEnum`.
@JsonEnum(valueField: 'json')
enum Role {
  dean('dean'),
  superAdmin('super_admin'),
  management('management'),
  reception('reception'),
  supervisor('supervisor'),
  student('student'),
  technician('technician'),
  unknown('unknown');

  const Role(this.json);

  final String json;
}

/// `RoundKindEnum`.
@JsonEnum(valueField: 'json')
enum RoundKind {
  morning('morning'),
  afternoon('afternoon'),
  unknown('unknown');

  const RoundKind(this.json);

  final String json;
}

/// `SexEnum`.
@JsonEnum(valueField: 'json')
enum Sex {
  male('male'),
  female('female'),
  unknown('unknown');

  const Sex(this.json);

  final String json;
}

/// `StepStatusEnum`.
@JsonEnum(valueField: 'json')
enum StepStatus {
  pending('pending'),
  submitted('submitted'),
  approved('approved'),
  returned('returned'),
  unknown('unknown');

  const StepStatus(this.json);

  final String json;
}

/// `SoftTissueAreaEnum`: where a soft tissue site is on the 3D mouth.
@JsonEnum(valueField: 'json')
enum MouthArea {
  lips('lips'),
  cheeks('cheeks'),
  gums('gums'),
  tongue('tongue'),
  floor('floor'),
  hardPalate('hard_palate'),
  softPalate('soft_palate'),
  throat('throat'),
  other('other'),
  unknown('unknown');

  const MouthArea(this.json);

  final String json;
}

/// `SurfaceEnum`.
@JsonEnum(valueField: 'json')
enum Surface {
  buccal('buccal'),
  lingual('lingual'),
  unknown('unknown');

  const Surface(this.json);

  final String json;
}

/// `TicketStatusEnum`.
@JsonEnum(valueField: 'json')
enum TicketStatus {
  open('open'),
  inProgress('in_progress'),
  externalRepair('external_repair'),
  resolved('resolved'),
  unknown('unknown');

  const TicketStatus(this.json);

  final String json;
}
