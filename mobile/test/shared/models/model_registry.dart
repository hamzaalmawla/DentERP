// Every schema of docs/openapi.yaml and the model or enum that maps it.

import 'package:spu_dental/shared/grading/grading_scheme.dart';
import 'package:spu_dental/shared/models/models.dart';

import 'openapi_schema.dart';

/// The object schemas and their models.
final List<ModelSpec<Object>> modelSpecs = [
  ModelSpec<LoginRequest>(
    'LoginRequestRequest',
    LoginRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<LoginResponse>(
    'LoginResponse',
    LoginResponse.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<RefreshRequest>(
    'RefreshRequestRequest',
    RefreshRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<TokenPair>('TokenPair', TokenPair.fromJson, (m) => m.toJson()),
  ModelSpec<ChangePasswordRequest>(
    'ChangePasswordRequestRequest',
    ChangePasswordRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Profile>('Profile', Profile.fromJson, (m) => m.toJson()),
  ModelSpec<DeviceRequest>(
    'DeviceRequestRequest',
    DeviceRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Device>('Device', Device.fromJson, (m) => m.toJson()),
  ModelSpec<Lookups>('Lookups', Lookups.fromJson, (m) => m.toJson()),
  ModelSpec<GradingScheme>(
    'GradingScheme',
    GradingScheme.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<NamedItem>('NamedItem', NamedItem.fromJson, (m) => m.toJson()),
  ModelSpec<CaseType>('CaseType', CaseType.fromJson, (m) => m.toJson()),
  ModelSpec<TreatmentType>(
    'TreatmentType',
    TreatmentType.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ToothCode>('ToothCode', ToothCode.fromJson, (m) => m.toJson()),
  ModelSpec<SoftTissueSite>('SoftTissueSite', SoftTissueSite.fromJson, (m) => m.toJson()),
  ModelSpec<MedicalHistoryItem>(
    'MedicalHistoryItem',
    MedicalHistoryItem.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<IndexDefinition>(
    'IndexDefinition',
    IndexDefinition.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<FaultCategory>(
    'FaultCategory',
    FaultCategory.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Session>('Session', Session.fromJson, (m) => m.toJson()),
  ModelSpec<LookupSettings>(
    'LookupSettings',
    LookupSettings.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ClinicWithChairs>(
    'ClinicWithChairs',
    ClinicWithChairs.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<MyClinic>('MyClinic', MyClinic.fromJson, (m) => m.toJson()),
  ModelSpec<Chair>('Chair', Chair.fromJson, (m) => m.toJson()),
  ModelSpec<ChairStatusRequest>(
    'ChairStatusRequest',
    ChairStatusRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ChairStatusResult>(
    'ChairStatusResult',
    ChairStatusResult.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<PatientRow>('PatientRow', PatientRow.fromJson, (m) => m.toJson()),
  ModelSpec<Patient>('Patient', Patient.fromJson, (m) => m.toJson()),
  ModelSpec<PatientSummary>(
    'PatientSummary',
    PatientSummary.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<PatientRecord>(
    'PatientRecord',
    PatientRecord.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<MedicalAlert>(
    'MedicalAlert',
    MedicalAlert.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Assignment>('Assignment', Assignment.fromJson, (m) => m.toJson()),
  ModelSpec<TransferRequest>(
    'TransferRequestRequest',
    TransferRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Transfer>('Transfer', Transfer.fromJson, (m) => m.toJson()),
  ModelSpec<QueueEntry>('QueueEntry', QueueEntry.fromJson, (m) => m.toJson()),
  ModelSpec<AssignRequest>(
    'AssignRequest',
    AssignRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<CancelQueueEntryRequest>(
    'CancelQueueEntryRequest',
    CancelQueueEntryRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Diagnosis>('Diagnosis', Diagnosis.fromJson, (m) => m.toJson()),
  ModelSpec<HistoryAnswer>(
    'HistoryAnswer',
    HistoryAnswer.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ToothFinding>(
    'ToothFinding',
    ToothFinding.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<SoftTissueFinding>(
    'SoftTissueFinding',
    SoftTissueFinding.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<IndexScore>('IndexScore', IndexScore.fromJson, (m) => m.toJson()),
  ModelSpec<PlanItem>('PlanItem', PlanItem.fromJson, (m) => m.toJson()),
  ModelSpec<PlanEntryRequest>(
    'PlanEntryRequest',
    PlanEntryRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<CreateDiagnosisRequest>(
    'CreateRequest',
    CreateDiagnosisRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<DraftUpdateRequest>(
    'PatchedDraftUpdateRequest',
    DraftUpdateRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<DiagnosisSupervisor>(
    'DiagnosisSupervisor',
    DiagnosisSupervisor.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<CaseToComplete>(
    'CaseToComplete',
    CaseToComplete.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<DiagnosisToRefer>(
    'DiagnosisToRefer',
    DiagnosisToRefer.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<SubmitDiagnosisRequest>(
    'SubmitRequest',
    SubmitDiagnosisRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ReturnDiagnosisRequest>(
    'ReturnRequest',
    ReturnDiagnosisRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<AddXraysRequest>(
    'AddXraysRequest',
    AddXraysRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Media>('Media', Media.fromJson, (m) => m.toJson()),
  ModelSpec<MediaLinks>('MediaLinks', MediaLinks.fromJson, (m) => m.toJson()),
  ModelSpec<SensorImage>(
    'SensorImage',
    SensorImage.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<TakeSensorImageRequest>(
    'TakeSensorImageRequest',
    TakeSensorImageRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Owner>('Owner', Owner.fromJson, (m) => m.toJson()),
  ModelSpec<WorkCardListItem>(
    'WorkCardListItem',
    WorkCardListItem.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<WorkCardDetail>(
    'WorkCardDetail',
    WorkCardDetail.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<WorkCard>('WorkCard', WorkCard.fromJson, (m) => m.toJson()),
  ModelSpec<WorkCardProgress>(
    'WorkCardProgress',
    WorkCardProgress.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Progress>('Progress', Progress.fromJson, (m) => m.toJson()),
  ModelSpec<CaseDetail>('CaseDetail', CaseDetail.fromJson, (m) => m.toJson()),
  ModelSpec<Case>('Case', Case.fromJson, (m) => m.toJson()),
  ModelSpec<CaseStep>('Step', CaseStep.fromJson, (m) => m.toJson()),
  ModelSpec<StepSubmitRequest>(
    'StepSubmitRequest',
    StepSubmitRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<StepApproveRequest>(
    'StepApproveRequest',
    StepApproveRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<StepReturnRequest>(
    'StepReturnRequest',
    StepReturnRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<StepXraysRequest>(
    'StepXraysRequest',
    StepXraysRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ApprovalItem>(
    'ApprovalItem',
    ApprovalItem.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Referral>('Referral', Referral.fromJson, (m) => m.toJson()),
  ModelSpec<ReferralAssigned>(
    'ReferralAssigned',
    ReferralAssigned.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ReferralCreateRequest>(
    'ReferralCreateRequest',
    ReferralCreateRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ReferralRejectRequest>(
    'ReferralRejectRequest',
    ReferralRejectRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ReferralAssignRequest>(
    'ReferralAssignRequest',
    ReferralAssignRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Candidate>('Candidate', Candidate.fromJson, (m) => m.toJson()),
  ModelSpec<ScheduleEntry>(
    'ScheduleEntry',
    ScheduleEntry.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ClinicDay>('ClinicDay', ClinicDay.fromJson, (m) => m.toJson()),
  ModelSpec<PlanSession>(
    'PlanSession',
    PlanSession.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<PlanChair>('PlanChair', PlanChair.fromJson, (m) => m.toJson()),
  ModelSpec<PlanCourse>('PlanCourse', PlanCourse.fromJson, (m) => m.toJson()),
  ModelSpec<DayCell>('DayCell', DayCell.fromJson, (m) => m.toJson()),
  ModelSpec<DayStudent>('DayStudent', DayStudent.fromJson, (m) => m.toJson()),
  ModelSpec<ChairAssignment>(
    'ChairAssignment',
    ChairAssignment.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<AttendanceRequest>(
    'AttendanceRequest',
    AttendanceRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<AttendanceMark>(
    'AttendanceMarkRequest',
    AttendanceMark.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<MoveRequest>(
    'MoveRequest',
    MoveRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ClinicNow>('ClinicNow', ClinicNow.fromJson, (m) => m.toJson()),
  ModelSpec<ChairNow>('ChairNow', ChairNow.fromJson, (m) => m.toJson()),
  ModelSpec<BoardStudent>(
    'BoardStudent',
    BoardStudent.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<SeatableStudent>(
    'SeatableStudent',
    SeatableStudent.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<SeatRequest>(
    'SeatRequest',
    SeatRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Occupancy>('Occupancy', Occupancy.fromJson, (m) => m.toJson()),
  ModelSpec<RoundCreateRequest>(
    'RoundCreateRequest',
    RoundCreateRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<FailedCheckRequest>(
    'FailedCheckRequest',
    FailedCheckRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Round>('Round', Round.fromJson, (m) => m.toJson()),
  ModelSpec<ChairCheck>('ChairCheck', ChairCheck.fromJson, (m) => m.toJson()),
  ModelSpec<Ticket>('Ticket', Ticket.fromJson, (m) => m.toJson()),
  ModelSpec<TicketCreateRequest>(
    'TicketCreateRequest',
    TicketCreateRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<TicketExternalRequest>(
    'TicketExternalRequest',
    TicketExternalRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<TicketResolveRequest>(
    'TicketResolveRequest',
    TicketResolveRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<TicketEvent>(
    'TicketEvent',
    TicketEvent.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<TicketWithEvents>(
    'TicketWithEvents',
    TicketWithEvents.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ChairHistory>(
    'ChairHistory',
    ChairHistory.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<HistoryRound>(
    'HistoryRound',
    HistoryRound.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<NotificationPage>(
    'NotificationPage',
    NotificationPage.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<AppNotification>(
    'Notification',
    AppNotification.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<NotificationTarget>(
    'NotificationTarget',
    NotificationTarget.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<MarkReadRequest>(
    'MarkReadRequestRequest',
    MarkReadRequest.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<MarkReadResponse>(
    'MarkReadResponse',
    MarkReadResponse.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ApiErrorBody>('Error', ApiErrorBody.fromJson, (m) => m.toJson()),
  ModelSpec<HistoryAnswer>(
    'HistoryAnswerRequest',
    HistoryAnswer.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<ToothFinding>(
    'ToothFindingRequest',
    ToothFinding.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<SoftTissueFinding>(
    'SoftTissueFindingRequest',
    SoftTissueFinding.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<IndexScore>(
    'IndexScoreRequest',
    IndexScore.fromJson,
    (m) => m.toJson(),
  ),
  ModelSpec<Paginated<PatientRow>>(
    'PatientPage',
    (json) => Paginated<PatientRow>.fromJson(
      json,
      (row) => PatientRow.fromJson(row! as Map<String, dynamic>),
    ),
    (page) => page.toJson((row) => row.toJson()),
  ),
];

/// The enum schemas and the wire values of their Dart enums.
final List<EnumSpec> enumSpecs = [
  EnumSpec('AnswerTypeEnum', [
    for (final v in AnswerType.values)
      if (v != AnswerType.unknown) v.json,
  ]),
  EnumSpec('ApprovalItemTypeEnum', [
    for (final v in ApprovalItemType.values)
      if (v != ApprovalItemType.unknown) v.json,
  ]),
  EnumSpec('GradingSchemeTypeEnum', [
    for (final v in GradingType.values)
      if (v != GradingType.unknown) v.json,
  ]),
  EnumSpec('CaseKindEnum', [
    for (final v in CaseKind.values)
      if (v != CaseKind.unknown) v.json,
  ]),
  EnumSpec('CaseStatusEnum', [
    for (final v in CaseStatus.values)
      if (v != CaseStatus.unknown) v.json,
  ]),
  EnumSpec('ChairStatusEnum', [
    for (final v in ChairStatus.values)
      if (v != ChairStatus.unknown) v.json,
  ]),
  EnumSpec('ClinicTypeEnum', [
    for (final v in ClinicType.values)
      if (v != ClinicType.unknown) v.json,
  ]),
  EnumSpec('DiagnosisStatusEnum', [
    for (final v in DiagnosisStatus.values)
      if (v != DiagnosisStatus.unknown) v.json,
  ]),
  EnumSpec('EndReasonEnum', [
    for (final v in EndReason.values)
      if (v != EndReason.unknown) v.json,
  ]),
  EnumSpec('IndexKindEnum', [
    for (final v in IndexKind.values)
      if (v != IndexKind.unknown) v.json,
  ]),
  EnumSpec('MediaKindEnum', [
    for (final v in MediaKind.values)
      if (v != MediaKind.unknown) v.json,
  ]),
  EnumSpec('OwnerKindEnum', [
    for (final v in OwnerKind.values)
      if (v != OwnerKind.unknown) v.json,
  ]),
  EnumSpec('PlanItemStatusEnum', [
    for (final v in PlanItemStatus.values)
      if (v != PlanItemStatus.unknown) v.json,
  ]),
  EnumSpec('PlatformEnum', [
    for (final v in DevicePlatform.values)
      if (v != DevicePlatform.unknown) v.json,
  ]),
  EnumSpec('PurposeEnum', [
    for (final v in AssignmentPurpose.values)
      if (v != AssignmentPurpose.unknown) v.json,
  ]),
  EnumSpec('QueueEntryStatusEnum', [
    for (final v in QueueEntryStatus.values)
      if (v != QueueEntryStatus.unknown) v.json,
  ]),
  EnumSpec('ReferralStatusEnum', [
    for (final v in ReferralStatus.values)
      if (v != ReferralStatus.unknown) v.json,
  ]),
  EnumSpec('RoleEnum', [
    for (final v in Role.values)
      if (v != Role.unknown) v.json,
  ]),
  EnumSpec('RoundKindEnum', [
    for (final v in RoundKind.values)
      if (v != RoundKind.unknown) v.json,
  ]),
  EnumSpec('SexEnum', [
    for (final v in Sex.values)
      if (v != Sex.unknown) v.json,
  ]),
  EnumSpec('StateEnum', [
    for (final v in ChairState.values)
      if (v != ChairState.unknown) v.json,
  ]),
  EnumSpec('StepStatusEnum', [
    for (final v in StepStatus.values)
      if (v != StepStatus.unknown) v.json,
  ]),
  EnumSpec('SoftTissueAreaEnum', [
    for (final v in MouthArea.values)
      if (v != MouthArea.unknown) v.json,
  ]),
  EnumSpec('SurfaceEnum', [
    for (final v in Surface.values)
      if (v != Surface.unknown) v.json,
  ]),
  EnumSpec('TicketStatusEnum', [
    for (final v in TicketStatus.values)
      if (v != TicketStatus.unknown) v.json,
  ]),
];

/// Schemas with no model, and why.
const Map<String, String> unmappedSchemas = {
  'NullEnum':
      'the null branch of a nullable enum; mapped as a nullable Dart enum',
  'UploadRequest':
      'multipart/form-data with the file; the media repository builds the form',
  'SensorBridge': 'the clinic Wi-Fi way, which the app no longer uses (decisions.md, 2026-12-27)',
  'SensorUploadRequest': 'sent by the program on the clinic PC, not by the app',
  'SensorUploaded':
      'the answer to the program on the clinic PC, not to the app',
  'SensorTaken': 'the answer to the program on the clinic PC, not to the app',
  'SensorTakenImage': 'part of SensorTaken',
};
