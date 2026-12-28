// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'json_config.dart';

part 'scheduling.freezed.dart';
part 'scheduling.g.dart';

/// `ScheduleEntry`: GET /schedule/.
@freezed
abstract class ScheduleEntry with _$ScheduleEntry {
  @apiJson
  const factory ScheduleEntry({
    required int assignmentId,
    @DateOnlyConverter() required DateTime day,
    required int sessionId,
    required String sessionNameAr,
    required String sessionNameEn,
    required String? startTime,
    required String? endTime,
    required int clinicId,
    required String clinicNumber,
    required String clinicNameAr,
    required String clinicNameEn,
    required int chairId,
    required String chairDisplayName,
    required int courseId,
    required String courseCode,
    required String courseNameAr,
    required String courseNameEn,
    required int studentId,
    required bool? present,
  }) = _ScheduleEntry;

  factory ScheduleEntry.fromJson(Map<String, dynamic> json) =>
      _$ScheduleEntryFromJson(json);
}

/// `ClinicDay`: GET /clinics/{id}/today/.
@freezed
abstract class ClinicDay with _$ClinicDay {
  @apiJson
  const factory ClinicDay({
    required int clinicId,
    required String clinicNumber,
    required String clinicNameAr,
    required String clinicNameEn,
    @DateOnlyConverter() required DateTime day,
    required List<PlanSession> sessions,
    required List<PlanChair> chairs,
    required List<PlanCourse> courses,
    required List<DayCell> cells,
  }) = _ClinicDay;

  factory ClinicDay.fromJson(Map<String, dynamic> json) =>
      _$ClinicDayFromJson(json);
}

/// `PlanSession`.
@freezed
abstract class PlanSession with _$PlanSession {
  @apiJson
  const factory PlanSession({
    required int id,
    required String nameAr,
    required String nameEn,
    required String startTime,
    required String endTime,
  }) = _PlanSession;

  factory PlanSession.fromJson(Map<String, dynamic> json) =>
      _$PlanSessionFromJson(json);
}

/// `PlanChair`.
@freezed
abstract class PlanChair with _$PlanChair {
  @apiJson
  const factory PlanChair({
    required int id,
    required int number,
    required String displayName,
    required bool inService,
  }) = _PlanChair;

  factory PlanChair.fromJson(Map<String, dynamic> json) =>
      _$PlanChairFromJson(json);
}

/// `PlanCourse`.
@freezed
abstract class PlanCourse with _$PlanCourse {
  @apiJson
  const factory PlanCourse({
    required int id,
    required String code,
    required String nameAr,
    required String nameEn,
    required int studentsPerChair,
  }) = _PlanCourse;

  factory PlanCourse.fromJson(Map<String, dynamic> json) =>
      _$PlanCourseFromJson(json);
}

/// `DayCell`.
@freezed
abstract class DayCell with _$DayCell {
  @apiJson
  const factory DayCell({
    required int sessionId,
    required int chairId,
    required int courseId,
    required List<DayStudent> students,
  }) = _DayCell;

  factory DayCell.fromJson(Map<String, dynamic> json) =>
      _$DayCellFromJson(json);
}

/// `DayStudent`.
@freezed
abstract class DayStudent with _$DayStudent {
  @apiJson
  const factory DayStudent({
    required int assignmentId,
    required int studentId,
    required String nameAr,
    required String nameEn,
    required String? universityId,
    required bool? present,
  }) = _DayStudent;

  factory DayStudent.fromJson(Map<String, dynamic> json) =>
      _$DayStudentFromJson(json);
}

/// `ChairAssignment`: POST /attendance/ and /assignments/{id}/move/.
@freezed
abstract class ChairAssignment with _$ChairAssignment {
  @apiJson
  const factory ChairAssignment({
    required int id,
    @DateOnlyConverter() required DateTime day,
    required int sessionId,
    required int clinicId,
    required int chairId,
    required int courseId,
    required int studentId,
    required bool? present,
  }) = _ChairAssignment;

  factory ChairAssignment.fromJson(Map<String, dynamic> json) =>
      _$ChairAssignmentFromJson(json);
}

/// `AttendanceRequest`: POST /attendance/ body.
@freezed
abstract class AttendanceRequest with _$AttendanceRequest {
  @requestJson
  const factory AttendanceRequest({required List<AttendanceMark> marks}) =
      _AttendanceRequest;

  factory AttendanceRequest.fromJson(Map<String, dynamic> json) =>
      _$AttendanceRequestFromJson(json);
}

/// `AttendanceMarkRequest`.
@freezed
abstract class AttendanceMark with _$AttendanceMark {
  @requestJson
  const factory AttendanceMark({
    required int assignmentId,
    required bool present,
  }) = _AttendanceMark;

  factory AttendanceMark.fromJson(Map<String, dynamic> json) =>
      _$AttendanceMarkFromJson(json);
}

/// `MoveRequest`: POST /assignments/{id}/move/ body.
@freezed
abstract class MoveRequest with _$MoveRequest {
  @requestJson
  const factory MoveRequest({required int chairId}) = _MoveRequest;

  factory MoveRequest.fromJson(Map<String, dynamic> json) =>
      _$MoveRequestFromJson(json);
}

/// `ClinicNow`: GET /clinics/{id}/chairs/now/.
@freezed
abstract class ClinicNow with _$ClinicNow {
  @apiJson
  const factory ClinicNow({
    required int id,
    required String number,
    required String nameAr,
    required String nameEn,
    required int layoutRows,
    required int layoutCols,
    required bool closed,
    required int? sessionId,
    required String sessionNameAr,
    required String sessionNameEn,
    required Map<String, int> counts,
    required List<ChairNow> chairs,
  }) = _ClinicNow;

  factory ClinicNow.fromJson(Map<String, dynamic> json) =>
      _$ClinicNowFromJson(json);
}

/// `ChairNow`.
@freezed
abstract class ChairNow with _$ChairNow {
  @apiJson
  const factory ChairNow({
    required int id,
    required int number,
    required String label,
    required String displayName,
    @JsonKey(unknownEnumValue: ChairState.unknown) required ChairState state,
    required int? layoutRow,
    required int? layoutCol,
    required List<BoardStudent> students,
    required DateTime? seatedAt,
    required String seatedByNameAr,
    required String seatedByNameEn,
    required String statusReason,
    required DateTime? statusSince,
    required int? ticketId,
    required String faultNameAr,
    required String faultNameEn,
  }) = _ChairNow;

  factory ChairNow.fromJson(Map<String, dynamic> json) =>
      _$ChairNowFromJson(json);
}

/// `BoardStudent`.
@freezed
abstract class BoardStudent with _$BoardStudent {
  @apiJson
  const factory BoardStudent({
    required int id,
    required String nameAr,
    required String nameEn,
    required String? universityId,
  }) = _BoardStudent;

  factory BoardStudent.fromJson(Map<String, dynamic> json) =>
      _$BoardStudentFromJson(json);
}

/// `SeatableStudent`: GET /clinics/{id}/seatable-students/.
@freezed
abstract class SeatableStudent with _$SeatableStudent {
  @apiJson
  const factory SeatableStudent({
    required int id,
    required String nameAr,
    required String nameEn,
    required String? universityId,
    required bool inClinicCourse,

    /// How many students the student's course in the clinic allows at one chair; null without
    /// a course there.
    required int? studentsPerChair,
    required int? chairId,
    required int? plannedChairId,
  }) = _SeatableStudent;

  factory SeatableStudent.fromJson(Map<String, dynamic> json) =>
      _$SeatableStudentFromJson(json);
}

/// `SeatRequest`: POST /chairs/{id}/seat/ body.
@freezed
abstract class SeatRequest with _$SeatRequest {
  @requestJson
  const factory SeatRequest({required List<int> studentIds}) = _SeatRequest;

  factory SeatRequest.fromJson(Map<String, dynamic> json) =>
      _$SeatRequestFromJson(json);
}

/// `Occupancy`: POST /chairs/{id}/seat/ and /chairs/{id}/free/.
@freezed
abstract class Occupancy with _$Occupancy {
  @apiJson
  const factory Occupancy({
    required int id,
    required int chairId,
    required int clinicId,
    @DateOnlyConverter() required DateTime day,
    required int sessionId,
    required List<int> studentIds,
    required int seatedById,
    required DateTime seatedAt,
    required DateTime endsAt,
    required int? freedById,
    required DateTime? freedAt,
    @JsonKey(unknownEnumValue: EndReason.unknown) required EndReason? endReason,
  }) = _Occupancy;

  factory Occupancy.fromJson(Map<String, dynamic> json) =>
      _$OccupancyFromJson(json);
}
