// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'maintenance.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RoundCreateRequest _$RoundCreateRequestFromJson(Map<String, dynamic> json) =>
    _RoundCreateRequest(
      clinicId: (json['clinic_id'] as num).toInt(),
      kind: $enumDecode(
        _$RoundKindEnumMap,
        json['kind'],
        unknownValue: RoundKind.unknown,
      ),
      failed: (json['failed'] as List<dynamic>?)
          ?.map((e) => FailedCheckRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RoundCreateRequestToJson(_RoundCreateRequest instance) =>
    <String, dynamic>{
      'clinic_id': instance.clinicId,
      'kind': _$RoundKindEnumMap[instance.kind]!,
      'failed': ?instance.failed?.map((e) => e.toJson()).toList(),
    };

const _$RoundKindEnumMap = {
  RoundKind.morning: 'morning',
  RoundKind.afternoon: 'afternoon',
  RoundKind.unknown: 'unknown',
};

_FailedCheckRequest _$FailedCheckRequestFromJson(Map<String, dynamic> json) =>
    _FailedCheckRequest(
      chairId: (json['chair_id'] as num).toInt(),
      itemId: (json['item_id'] as num?)?.toInt(),
      note: json['note'] as String,
      categoryId: (json['category_id'] as num?)?.toInt(),
      mediaIds: (json['media_ids'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
    );

Map<String, dynamic> _$FailedCheckRequestToJson(_FailedCheckRequest instance) =>
    <String, dynamic>{
      'chair_id': instance.chairId,
      'item_id': ?instance.itemId,
      'note': instance.note,
      'category_id': ?instance.categoryId,
      'media_ids': ?instance.mediaIds,
    };

_Round _$RoundFromJson(Map<String, dynamic> json) => _Round(
  id: (json['id'] as num).toInt(),
  clinicId: (json['clinic_id'] as num).toInt(),
  day: const DateOnlyConverter().fromJson(json['day'] as String),
  kind: $enumDecode(
    _$RoundKindEnumMap,
    json['kind'],
    unknownValue: RoundKind.unknown,
  ),
  byId: (json['by_id'] as num).toInt(),
  submittedAt: DateTime.parse(json['submitted_at'] as String),
  late: json['late'] as bool,
  failedChecks: (json['failed_checks'] as num).toInt(),
  checks: (json['checks'] as List<dynamic>)
      .map((e) => ChairCheck.fromJson(e as Map<String, dynamic>))
      .toList(),
  ticketIds: (json['ticket_ids'] as List<dynamic>)
      .map((e) => (e as num).toInt())
      .toList(),
);

Map<String, dynamic> _$RoundToJson(_Round instance) => <String, dynamic>{
  'id': instance.id,
  'clinic_id': instance.clinicId,
  'day': const DateOnlyConverter().toJson(instance.day),
  'kind': _$RoundKindEnumMap[instance.kind]!,
  'by_id': instance.byId,
  'submitted_at': instance.submittedAt.toIso8601String(),
  'late': instance.late,
  'failed_checks': instance.failedChecks,
  'checks': instance.checks.map((e) => e.toJson()).toList(),
  'ticket_ids': instance.ticketIds,
};

_ChairCheck _$ChairCheckFromJson(Map<String, dynamic> json) => _ChairCheck(
  id: (json['id'] as num).toInt(),
  chairId: (json['chair_id'] as num).toInt(),
  itemId: (json['item_id'] as num?)?.toInt(),
  ok: json['ok'] as bool,
  note: json['note'] as String,
  ticketId: (json['ticket_id'] as num?)?.toInt(),
);

Map<String, dynamic> _$ChairCheckToJson(_ChairCheck instance) =>
    <String, dynamic>{
      'id': instance.id,
      'chair_id': instance.chairId,
      'item_id': instance.itemId,
      'ok': instance.ok,
      'note': instance.note,
      'ticket_id': instance.ticketId,
    };

_Ticket _$TicketFromJson(Map<String, dynamic> json) => _Ticket(
  id: (json['id'] as num).toInt(),
  clinicId: (json['clinic_id'] as num).toInt(),
  chairId: (json['chair_id'] as num).toInt(),
  categoryId: (json['category_id'] as num).toInt(),
  blocksChair: json['blocks_chair'] as bool,
  status: $enumDecode(
    _$TicketStatusEnumMap,
    json['status'],
    unknownValue: TicketStatus.unknown,
  ),
  isExternal: json['is_external'] as bool,
  description: json['description'] as String,
  openedById: (json['opened_by_id'] as num?)?.toInt(),
  openedAt: DateTime.parse(json['opened_at'] as String),
  roundId: (json['round_id'] as num?)?.toInt(),
  chairCheckId: (json['chair_check_id'] as num?)?.toInt(),
  resolvedById: (json['resolved_by_id'] as num?)?.toInt(),
  resolution: json['resolution'] as String,
  resolvedAt: json['resolved_at'] == null
      ? null
      : DateTime.parse(json['resolved_at'] as String),
  ageDays: (json['age_days'] as num).toInt(),
);

Map<String, dynamic> _$TicketToJson(_Ticket instance) => <String, dynamic>{
  'id': instance.id,
  'clinic_id': instance.clinicId,
  'chair_id': instance.chairId,
  'category_id': instance.categoryId,
  'blocks_chair': instance.blocksChair,
  'status': _$TicketStatusEnumMap[instance.status]!,
  'is_external': instance.isExternal,
  'description': instance.description,
  'opened_by_id': instance.openedById,
  'opened_at': instance.openedAt.toIso8601String(),
  'round_id': instance.roundId,
  'chair_check_id': instance.chairCheckId,
  'resolved_by_id': instance.resolvedById,
  'resolution': instance.resolution,
  'resolved_at': instance.resolvedAt?.toIso8601String(),
  'age_days': instance.ageDays,
};

const _$TicketStatusEnumMap = {
  TicketStatus.open: 'open',
  TicketStatus.inProgress: 'in_progress',
  TicketStatus.externalRepair: 'external_repair',
  TicketStatus.resolved: 'resolved',
  TicketStatus.unknown: 'unknown',
};

_TicketCreateRequest _$TicketCreateRequestFromJson(Map<String, dynamic> json) =>
    _TicketCreateRequest(
      chairId: (json['chair_id'] as num).toInt(),
      categoryId: (json['category_id'] as num?)?.toInt(),
      description: json['description'] as String,
      mediaIds: (json['media_ids'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
    );

Map<String, dynamic> _$TicketCreateRequestToJson(
  _TicketCreateRequest instance,
) => <String, dynamic>{
  'chair_id': instance.chairId,
  'category_id': ?instance.categoryId,
  'description': instance.description,
  'media_ids': ?instance.mediaIds,
};

_TicketExternalRequest _$TicketExternalRequestFromJson(
  Map<String, dynamic> json,
) => _TicketExternalRequest(note: json['note'] as String);

Map<String, dynamic> _$TicketExternalRequestToJson(
  _TicketExternalRequest instance,
) => <String, dynamic>{'note': instance.note};

_TicketResolveRequest _$TicketResolveRequestFromJson(
  Map<String, dynamic> json,
) => _TicketResolveRequest(
  resolution: json['resolution'] as String,
  mediaIds: (json['media_ids'] as List<dynamic>?)
      ?.map((e) => (e as num).toInt())
      .toList(),
);

Map<String, dynamic> _$TicketResolveRequestToJson(
  _TicketResolveRequest instance,
) => <String, dynamic>{
  'resolution': instance.resolution,
  'media_ids': ?instance.mediaIds,
};

_TicketEvent _$TicketEventFromJson(Map<String, dynamic> json) => _TicketEvent(
  fromStatus: $enumDecodeNullable(
    _$TicketStatusEnumMap,
    json['from_status'],
    unknownValue: TicketStatus.unknown,
  ),
  toStatus: $enumDecode(
    _$TicketStatusEnumMap,
    json['to_status'],
    unknownValue: TicketStatus.unknown,
  ),
  byId: (json['by_id'] as num?)?.toInt(),
  note: json['note'] as String,
  at: DateTime.parse(json['at'] as String),
);

Map<String, dynamic> _$TicketEventToJson(_TicketEvent instance) =>
    <String, dynamic>{
      'from_status': _$TicketStatusEnumMap[instance.fromStatus],
      'to_status': _$TicketStatusEnumMap[instance.toStatus]!,
      'by_id': instance.byId,
      'note': instance.note,
      'at': instance.at.toIso8601String(),
    };

_TicketWithEvents _$TicketWithEventsFromJson(Map<String, dynamic> json) =>
    _TicketWithEvents(
      id: (json['id'] as num).toInt(),
      clinicId: (json['clinic_id'] as num).toInt(),
      chairId: (json['chair_id'] as num).toInt(),
      categoryId: (json['category_id'] as num).toInt(),
      blocksChair: json['blocks_chair'] as bool,
      status: $enumDecode(
        _$TicketStatusEnumMap,
        json['status'],
        unknownValue: TicketStatus.unknown,
      ),
      isExternal: json['is_external'] as bool,
      description: json['description'] as String,
      openedById: (json['opened_by_id'] as num?)?.toInt(),
      openedAt: DateTime.parse(json['opened_at'] as String),
      roundId: (json['round_id'] as num?)?.toInt(),
      chairCheckId: (json['chair_check_id'] as num?)?.toInt(),
      resolvedById: (json['resolved_by_id'] as num?)?.toInt(),
      resolution: json['resolution'] as String,
      resolvedAt: json['resolved_at'] == null
          ? null
          : DateTime.parse(json['resolved_at'] as String),
      ageDays: (json['age_days'] as num).toInt(),
      events: (json['events'] as List<dynamic>)
          .map((e) => TicketEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TicketWithEventsToJson(_TicketWithEvents instance) =>
    <String, dynamic>{
      'id': instance.id,
      'clinic_id': instance.clinicId,
      'chair_id': instance.chairId,
      'category_id': instance.categoryId,
      'blocks_chair': instance.blocksChair,
      'status': _$TicketStatusEnumMap[instance.status]!,
      'is_external': instance.isExternal,
      'description': instance.description,
      'opened_by_id': instance.openedById,
      'opened_at': instance.openedAt.toIso8601String(),
      'round_id': instance.roundId,
      'chair_check_id': instance.chairCheckId,
      'resolved_by_id': instance.resolvedById,
      'resolution': instance.resolution,
      'resolved_at': instance.resolvedAt?.toIso8601String(),
      'age_days': instance.ageDays,
      'events': instance.events.map((e) => e.toJson()).toList(),
    };

_ChairHistory _$ChairHistoryFromJson(Map<String, dynamic> json) =>
    _ChairHistory(
      chairId: (json['chair_id'] as num).toInt(),
      clinicId: (json['clinic_id'] as num).toInt(),
      status: $enumDecode(
        _$ChairStatusEnumMap,
        json['status'],
        unknownValue: ChairStatus.unknown,
      ),
      rounds: (json['rounds'] as List<dynamic>)
          .map((e) => HistoryRound.fromJson(e as Map<String, dynamic>))
          .toList(),
      tickets: (json['tickets'] as List<dynamic>)
          .map((e) => TicketWithEvents.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ChairHistoryToJson(_ChairHistory instance) =>
    <String, dynamic>{
      'chair_id': instance.chairId,
      'clinic_id': instance.clinicId,
      'status': _$ChairStatusEnumMap[instance.status]!,
      'rounds': instance.rounds.map((e) => e.toJson()).toList(),
      'tickets': instance.tickets.map((e) => e.toJson()).toList(),
    };

const _$ChairStatusEnumMap = {
  ChairStatus.inService: 'in_service',
  ChairStatus.outOfService: 'out_of_service',
  ChairStatus.unknown: 'unknown',
};

_HistoryRound _$HistoryRoundFromJson(Map<String, dynamic> json) =>
    _HistoryRound(
      roundId: (json['round_id'] as num).toInt(),
      day: const DateOnlyConverter().fromJson(json['day'] as String),
      kind: $enumDecode(
        _$RoundKindEnumMap,
        json['kind'],
        unknownValue: RoundKind.unknown,
      ),
      byId: (json['by_id'] as num).toInt(),
      submittedAt: DateTime.parse(json['submitted_at'] as String),
      late: json['late'] as bool,
      checks: (json['checks'] as List<dynamic>)
          .map((e) => ChairCheck.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$HistoryRoundToJson(_HistoryRound instance) =>
    <String, dynamic>{
      'round_id': instance.roundId,
      'day': const DateOnlyConverter().toJson(instance.day),
      'kind': _$RoundKindEnumMap[instance.kind]!,
      'by_id': instance.byId,
      'submitted_at': instance.submittedAt.toIso8601String(),
      'late': instance.late,
      'checks': instance.checks.map((e) => e.toJson()).toList(),
    };
