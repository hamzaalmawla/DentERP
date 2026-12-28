// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scheduling.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ScheduleEntry _$ScheduleEntryFromJson(Map<String, dynamic> json) =>
    _ScheduleEntry(
      assignmentId: (json['assignment_id'] as num).toInt(),
      day: const DateOnlyConverter().fromJson(json['day'] as String),
      sessionId: (json['session_id'] as num).toInt(),
      sessionNameAr: json['session_name_ar'] as String,
      sessionNameEn: json['session_name_en'] as String,
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      clinicId: (json['clinic_id'] as num).toInt(),
      clinicNumber: json['clinic_number'] as String,
      clinicNameAr: json['clinic_name_ar'] as String,
      clinicNameEn: json['clinic_name_en'] as String,
      chairId: (json['chair_id'] as num).toInt(),
      chairDisplayName: json['chair_display_name'] as String,
      courseId: (json['course_id'] as num).toInt(),
      courseCode: json['course_code'] as String,
      courseNameAr: json['course_name_ar'] as String,
      courseNameEn: json['course_name_en'] as String,
      studentId: (json['student_id'] as num).toInt(),
      present: json['present'] as bool?,
    );

Map<String, dynamic> _$ScheduleEntryToJson(_ScheduleEntry instance) =>
    <String, dynamic>{
      'assignment_id': instance.assignmentId,
      'day': const DateOnlyConverter().toJson(instance.day),
      'session_id': instance.sessionId,
      'session_name_ar': instance.sessionNameAr,
      'session_name_en': instance.sessionNameEn,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'clinic_id': instance.clinicId,
      'clinic_number': instance.clinicNumber,
      'clinic_name_ar': instance.clinicNameAr,
      'clinic_name_en': instance.clinicNameEn,
      'chair_id': instance.chairId,
      'chair_display_name': instance.chairDisplayName,
      'course_id': instance.courseId,
      'course_code': instance.courseCode,
      'course_name_ar': instance.courseNameAr,
      'course_name_en': instance.courseNameEn,
      'student_id': instance.studentId,
      'present': instance.present,
    };

_ClinicDay _$ClinicDayFromJson(Map<String, dynamic> json) => _ClinicDay(
  clinicId: (json['clinic_id'] as num).toInt(),
  clinicNumber: json['clinic_number'] as String,
  clinicNameAr: json['clinic_name_ar'] as String,
  clinicNameEn: json['clinic_name_en'] as String,
  day: const DateOnlyConverter().fromJson(json['day'] as String),
  sessions: (json['sessions'] as List<dynamic>)
      .map((e) => PlanSession.fromJson(e as Map<String, dynamic>))
      .toList(),
  chairs: (json['chairs'] as List<dynamic>)
      .map((e) => PlanChair.fromJson(e as Map<String, dynamic>))
      .toList(),
  courses: (json['courses'] as List<dynamic>)
      .map((e) => PlanCourse.fromJson(e as Map<String, dynamic>))
      .toList(),
  cells: (json['cells'] as List<dynamic>)
      .map((e) => DayCell.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ClinicDayToJson(_ClinicDay instance) =>
    <String, dynamic>{
      'clinic_id': instance.clinicId,
      'clinic_number': instance.clinicNumber,
      'clinic_name_ar': instance.clinicNameAr,
      'clinic_name_en': instance.clinicNameEn,
      'day': const DateOnlyConverter().toJson(instance.day),
      'sessions': instance.sessions.map((e) => e.toJson()).toList(),
      'chairs': instance.chairs.map((e) => e.toJson()).toList(),
      'courses': instance.courses.map((e) => e.toJson()).toList(),
      'cells': instance.cells.map((e) => e.toJson()).toList(),
    };

_PlanSession _$PlanSessionFromJson(Map<String, dynamic> json) => _PlanSession(
  id: (json['id'] as num).toInt(),
  nameAr: json['name_ar'] as String,
  nameEn: json['name_en'] as String,
  startTime: json['start_time'] as String,
  endTime: json['end_time'] as String,
);

Map<String, dynamic> _$PlanSessionToJson(_PlanSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name_ar': instance.nameAr,
      'name_en': instance.nameEn,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
    };

_PlanChair _$PlanChairFromJson(Map<String, dynamic> json) => _PlanChair(
  id: (json['id'] as num).toInt(),
  number: (json['number'] as num).toInt(),
  displayName: json['display_name'] as String,
  inService: json['in_service'] as bool,
);

Map<String, dynamic> _$PlanChairToJson(_PlanChair instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'display_name': instance.displayName,
      'in_service': instance.inService,
    };

_PlanCourse _$PlanCourseFromJson(Map<String, dynamic> json) => _PlanCourse(
  id: (json['id'] as num).toInt(),
  code: json['code'] as String,
  nameAr: json['name_ar'] as String,
  nameEn: json['name_en'] as String,
  studentsPerChair: (json['students_per_chair'] as num).toInt(),
);

Map<String, dynamic> _$PlanCourseToJson(_PlanCourse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name_ar': instance.nameAr,
      'name_en': instance.nameEn,
      'students_per_chair': instance.studentsPerChair,
    };

_DayCell _$DayCellFromJson(Map<String, dynamic> json) => _DayCell(
  sessionId: (json['session_id'] as num).toInt(),
  chairId: (json['chair_id'] as num).toInt(),
  courseId: (json['course_id'] as num).toInt(),
  students: (json['students'] as List<dynamic>)
      .map((e) => DayStudent.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$DayCellToJson(_DayCell instance) => <String, dynamic>{
  'session_id': instance.sessionId,
  'chair_id': instance.chairId,
  'course_id': instance.courseId,
  'students': instance.students.map((e) => e.toJson()).toList(),
};

_DayStudent _$DayStudentFromJson(Map<String, dynamic> json) => _DayStudent(
  assignmentId: (json['assignment_id'] as num).toInt(),
  studentId: (json['student_id'] as num).toInt(),
  nameAr: json['name_ar'] as String,
  nameEn: json['name_en'] as String,
  universityId: json['university_id'] as String?,
  present: json['present'] as bool?,
);

Map<String, dynamic> _$DayStudentToJson(_DayStudent instance) =>
    <String, dynamic>{
      'assignment_id': instance.assignmentId,
      'student_id': instance.studentId,
      'name_ar': instance.nameAr,
      'name_en': instance.nameEn,
      'university_id': instance.universityId,
      'present': instance.present,
    };

_ChairAssignment _$ChairAssignmentFromJson(Map<String, dynamic> json) =>
    _ChairAssignment(
      id: (json['id'] as num).toInt(),
      day: const DateOnlyConverter().fromJson(json['day'] as String),
      sessionId: (json['session_id'] as num).toInt(),
      clinicId: (json['clinic_id'] as num).toInt(),
      chairId: (json['chair_id'] as num).toInt(),
      courseId: (json['course_id'] as num).toInt(),
      studentId: (json['student_id'] as num).toInt(),
      present: json['present'] as bool?,
    );

Map<String, dynamic> _$ChairAssignmentToJson(_ChairAssignment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'day': const DateOnlyConverter().toJson(instance.day),
      'session_id': instance.sessionId,
      'clinic_id': instance.clinicId,
      'chair_id': instance.chairId,
      'course_id': instance.courseId,
      'student_id': instance.studentId,
      'present': instance.present,
    };

_AttendanceRequest _$AttendanceRequestFromJson(Map<String, dynamic> json) =>
    _AttendanceRequest(
      marks: (json['marks'] as List<dynamic>)
          .map((e) => AttendanceMark.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AttendanceRequestToJson(_AttendanceRequest instance) =>
    <String, dynamic>{'marks': instance.marks.map((e) => e.toJson()).toList()};

_AttendanceMark _$AttendanceMarkFromJson(Map<String, dynamic> json) =>
    _AttendanceMark(
      assignmentId: (json['assignment_id'] as num).toInt(),
      present: json['present'] as bool,
    );

Map<String, dynamic> _$AttendanceMarkToJson(_AttendanceMark instance) =>
    <String, dynamic>{
      'assignment_id': instance.assignmentId,
      'present': instance.present,
    };

_MoveRequest _$MoveRequestFromJson(Map<String, dynamic> json) =>
    _MoveRequest(chairId: (json['chair_id'] as num).toInt());

Map<String, dynamic> _$MoveRequestToJson(_MoveRequest instance) =>
    <String, dynamic>{'chair_id': instance.chairId};

_ClinicNow _$ClinicNowFromJson(Map<String, dynamic> json) => _ClinicNow(
  id: (json['id'] as num).toInt(),
  number: json['number'] as String,
  nameAr: json['name_ar'] as String,
  nameEn: json['name_en'] as String,
  layoutRows: (json['layout_rows'] as num).toInt(),
  layoutCols: (json['layout_cols'] as num).toInt(),
  closed: json['closed'] as bool,
  sessionId: (json['session_id'] as num?)?.toInt(),
  sessionNameAr: json['session_name_ar'] as String,
  sessionNameEn: json['session_name_en'] as String,
  counts: Map<String, int>.from(json['counts'] as Map),
  chairs: (json['chairs'] as List<dynamic>)
      .map((e) => ChairNow.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ClinicNowToJson(_ClinicNow instance) =>
    <String, dynamic>{
      'id': instance.id,
      'number': instance.number,
      'name_ar': instance.nameAr,
      'name_en': instance.nameEn,
      'layout_rows': instance.layoutRows,
      'layout_cols': instance.layoutCols,
      'closed': instance.closed,
      'session_id': instance.sessionId,
      'session_name_ar': instance.sessionNameAr,
      'session_name_en': instance.sessionNameEn,
      'counts': instance.counts,
      'chairs': instance.chairs.map((e) => e.toJson()).toList(),
    };

_ChairNow _$ChairNowFromJson(Map<String, dynamic> json) => _ChairNow(
  id: (json['id'] as num).toInt(),
  number: (json['number'] as num).toInt(),
  label: json['label'] as String,
  displayName: json['display_name'] as String,
  state: $enumDecode(
    _$ChairStateEnumMap,
    json['state'],
    unknownValue: ChairState.unknown,
  ),
  layoutRow: (json['layout_row'] as num?)?.toInt(),
  layoutCol: (json['layout_col'] as num?)?.toInt(),
  students: (json['students'] as List<dynamic>)
      .map((e) => BoardStudent.fromJson(e as Map<String, dynamic>))
      .toList(),
  seatedAt: json['seated_at'] == null
      ? null
      : DateTime.parse(json['seated_at'] as String),
  seatedByNameAr: json['seated_by_name_ar'] as String,
  seatedByNameEn: json['seated_by_name_en'] as String,
  statusReason: json['status_reason'] as String,
  statusSince: json['status_since'] == null
      ? null
      : DateTime.parse(json['status_since'] as String),
  ticketId: (json['ticket_id'] as num?)?.toInt(),
  faultNameAr: json['fault_name_ar'] as String,
  faultNameEn: json['fault_name_en'] as String,
);

Map<String, dynamic> _$ChairNowToJson(_ChairNow instance) => <String, dynamic>{
  'id': instance.id,
  'number': instance.number,
  'label': instance.label,
  'display_name': instance.displayName,
  'state': _$ChairStateEnumMap[instance.state]!,
  'layout_row': instance.layoutRow,
  'layout_col': instance.layoutCol,
  'students': instance.students.map((e) => e.toJson()).toList(),
  'seated_at': instance.seatedAt?.toIso8601String(),
  'seated_by_name_ar': instance.seatedByNameAr,
  'seated_by_name_en': instance.seatedByNameEn,
  'status_reason': instance.statusReason,
  'status_since': instance.statusSince?.toIso8601String(),
  'ticket_id': instance.ticketId,
  'fault_name_ar': instance.faultNameAr,
  'fault_name_en': instance.faultNameEn,
};

const _$ChairStateEnumMap = {
  ChairState.outOfService: 'out_of_service',
  ChairState.busy: 'busy',
  ChairState.reserved: 'reserved',
  ChairState.available: 'available',
  ChairState.unknown: 'unknown',
};

_BoardStudent _$BoardStudentFromJson(Map<String, dynamic> json) =>
    _BoardStudent(
      id: (json['id'] as num).toInt(),
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String,
      universityId: json['university_id'] as String?,
    );

Map<String, dynamic> _$BoardStudentToJson(_BoardStudent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name_ar': instance.nameAr,
      'name_en': instance.nameEn,
      'university_id': instance.universityId,
    };

_SeatableStudent _$SeatableStudentFromJson(Map<String, dynamic> json) =>
    _SeatableStudent(
      id: (json['id'] as num).toInt(),
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String,
      universityId: json['university_id'] as String?,
      inClinicCourse: json['in_clinic_course'] as bool,
      studentsPerChair: (json['students_per_chair'] as num?)?.toInt(),
      chairId: (json['chair_id'] as num?)?.toInt(),
      plannedChairId: (json['planned_chair_id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$SeatableStudentToJson(_SeatableStudent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name_ar': instance.nameAr,
      'name_en': instance.nameEn,
      'university_id': instance.universityId,
      'in_clinic_course': instance.inClinicCourse,
      'students_per_chair': instance.studentsPerChair,
      'chair_id': instance.chairId,
      'planned_chair_id': instance.plannedChairId,
    };

_SeatRequest _$SeatRequestFromJson(Map<String, dynamic> json) => _SeatRequest(
  studentIds: (json['student_ids'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
);

Map<String, dynamic> _$SeatRequestToJson(_SeatRequest instance) =>
    <String, dynamic>{'student_ids': instance.studentIds};

_Occupancy _$OccupancyFromJson(Map<String, dynamic> json) => _Occupancy(
  id: (json['id'] as num).toInt(),
  chairId: (json['chair_id'] as num).toInt(),
  clinicId: (json['clinic_id'] as num).toInt(),
  day: const DateOnlyConverter().fromJson(json['day'] as String),
  sessionId: (json['session_id'] as num).toInt(),
  studentIds: (json['student_ids'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
  seatedById: (json['seated_by_id'] as num).toInt(),
  seatedAt: DateTime.parse(json['seated_at'] as String),
  endsAt: DateTime.parse(json['ends_at'] as String),
  freedById: (json['freed_by_id'] as num?)?.toInt(),
  freedAt: json['freed_at'] == null
      ? null
      : DateTime.parse(json['freed_at'] as String),
  endReason: $enumDecodeNullable(
    _$EndReasonEnumMap,
    json['end_reason'],
    unknownValue: EndReason.unknown,
  ),
);

Map<String, dynamic> _$OccupancyToJson(_Occupancy instance) =>
    <String, dynamic>{
      'id': instance.id,
      'chair_id': instance.chairId,
      'clinic_id': instance.clinicId,
      'day': const DateOnlyConverter().toJson(instance.day),
      'session_id': instance.sessionId,
      'student_ids': instance.studentIds,
      'seated_by_id': instance.seatedById,
      'seated_at': instance.seatedAt.toIso8601String(),
      'ends_at': instance.endsAt.toIso8601String(),
      'freed_by_id': instance.freedById,
      'freed_at': instance.freedAt?.toIso8601String(),
      'end_reason': _$EndReasonEnumMap[instance.endReason],
    };

const _$EndReasonEnumMap = {
  EndReason.freed: 'freed',
  EndReason.sessionEnd: 'session_end',
  EndReason.unknown: 'unknown',
};
