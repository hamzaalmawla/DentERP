// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'json_config.dart';

part 'maintenance.freezed.dart';
part 'maintenance.g.dart';

/// `RoundCreateRequest`: POST /rounds/ body.
@freezed
abstract class RoundCreateRequest with _$RoundCreateRequest {
  @requestJson
  const factory RoundCreateRequest({
    required int clinicId,
    @JsonKey(unknownEnumValue: RoundKind.unknown) required RoundKind kind,
    List<FailedCheckRequest>? failed,
  }) = _RoundCreateRequest;

  factory RoundCreateRequest.fromJson(Map<String, dynamic> json) =>
      _$RoundCreateRequestFromJson(json);
}

/// `FailedCheckRequest`.
@freezed
abstract class FailedCheckRequest with _$FailedCheckRequest {
  @requestJson
  const factory FailedCheckRequest({
    required int chairId,
    int? itemId,
    required String note,
    int? categoryId,
    List<int>? mediaIds,
  }) = _FailedCheckRequest;

  factory FailedCheckRequest.fromJson(Map<String, dynamic> json) =>
      _$FailedCheckRequestFromJson(json);
}

/// `Round`: POST /rounds/.
@freezed
abstract class Round with _$Round {
  @apiJson
  const factory Round({
    required int id,
    required int clinicId,
    @DateOnlyConverter() required DateTime day,
    @JsonKey(unknownEnumValue: RoundKind.unknown) required RoundKind kind,
    required int byId,
    required DateTime submittedAt,

    /// Sent after the hours of this round.
    required bool late,
    required int failedChecks,
    required List<ChairCheck> checks,
    required List<int> ticketIds,
  }) = _Round;

  factory Round.fromJson(Map<String, dynamic> json) => _$RoundFromJson(json);
}

/// `ChairCheck`.
@freezed
abstract class ChairCheck with _$ChairCheck {
  @apiJson
  const factory ChairCheck({
    required int id,
    required int chairId,
    required int? itemId,
    required bool ok,
    required String note,
    required int? ticketId,
  }) = _ChairCheck;

  factory ChairCheck.fromJson(Map<String, dynamic> json) =>
      _$ChairCheckFromJson(json);
}

/// `Ticket`: GET, POST /tickets/ and start/external/resolve.
@freezed
abstract class Ticket with _$Ticket {
  @apiJson
  const factory Ticket({
    required int id,
    required int clinicId,
    required int chairId,
    required int categoryId,
    required bool blocksChair,
    @JsonKey(unknownEnumValue: TicketStatus.unknown)
    required TicketStatus status,
    required bool isExternal,
    required String description,
    required int? openedById,
    required DateTime openedAt,
    required int? roundId,
    required int? chairCheckId,
    required int? resolvedById,
    required String resolution,
    required DateTime? resolvedAt,
    required int ageDays,
  }) = _Ticket;

  factory Ticket.fromJson(Map<String, dynamic> json) => _$TicketFromJson(json);
}

/// `TicketCreateRequest`.
@freezed
abstract class TicketCreateRequest with _$TicketCreateRequest {
  @requestJson
  const factory TicketCreateRequest({
    required int chairId,
    int? categoryId,
    required String description,
    List<int>? mediaIds,
  }) = _TicketCreateRequest;

  factory TicketCreateRequest.fromJson(Map<String, dynamic> json) =>
      _$TicketCreateRequestFromJson(json);
}

/// `TicketExternalRequest`.
@freezed
abstract class TicketExternalRequest with _$TicketExternalRequest {
  @requestJson
  const factory TicketExternalRequest({required String note}) =
      _TicketExternalRequest;

  factory TicketExternalRequest.fromJson(Map<String, dynamic> json) =>
      _$TicketExternalRequestFromJson(json);
}

/// `TicketResolveRequest`.
@freezed
abstract class TicketResolveRequest with _$TicketResolveRequest {
  @requestJson
  const factory TicketResolveRequest({
    required String resolution,
    List<int>? mediaIds,
  }) = _TicketResolveRequest;

  factory TicketResolveRequest.fromJson(Map<String, dynamic> json) =>
      _$TicketResolveRequestFromJson(json);
}

/// `TicketEvent`.
@freezed
abstract class TicketEvent with _$TicketEvent {
  @apiJson
  const factory TicketEvent({
    @JsonKey(unknownEnumValue: TicketStatus.unknown)
    required TicketStatus? fromStatus,
    @JsonKey(unknownEnumValue: TicketStatus.unknown)
    required TicketStatus toStatus,
    required int? byId,
    required String note,
    required DateTime at,
  }) = _TicketEvent;

  factory TicketEvent.fromJson(Map<String, dynamic> json) =>
      _$TicketEventFromJson(json);
}

/// `TicketWithEvents`.
@freezed
abstract class TicketWithEvents with _$TicketWithEvents {
  @apiJson
  const factory TicketWithEvents({
    required int id,
    required int clinicId,
    required int chairId,
    required int categoryId,
    required bool blocksChair,
    @JsonKey(unknownEnumValue: TicketStatus.unknown)
    required TicketStatus status,
    required bool isExternal,
    required String description,
    required int? openedById,
    required DateTime openedAt,
    required int? roundId,
    required int? chairCheckId,
    required int? resolvedById,
    required String resolution,
    required DateTime? resolvedAt,
    required int ageDays,
    required List<TicketEvent> events,
  }) = _TicketWithEvents;

  factory TicketWithEvents.fromJson(Map<String, dynamic> json) =>
      _$TicketWithEventsFromJson(json);
}

/// `ChairHistory`: GET /chairs/{id}/history/.
@freezed
abstract class ChairHistory with _$ChairHistory {
  @apiJson
  const factory ChairHistory({
    required int chairId,
    required int clinicId,
    @JsonKey(unknownEnumValue: ChairStatus.unknown) required ChairStatus status,
    required List<HistoryRound> rounds,
    required List<TicketWithEvents> tickets,
  }) = _ChairHistory;

  factory ChairHistory.fromJson(Map<String, dynamic> json) =>
      _$ChairHistoryFromJson(json);
}

/// `HistoryRound`.
@freezed
abstract class HistoryRound with _$HistoryRound {
  @apiJson
  const factory HistoryRound({
    required int roundId,
    @DateOnlyConverter() required DateTime day,
    @JsonKey(unknownEnumValue: RoundKind.unknown) required RoundKind kind,
    required int byId,
    required DateTime submittedAt,

    /// Sent after the hours of this round.
    required bool late,
    required List<ChairCheck> checks,
  }) = _HistoryRound;

  factory HistoryRound.fromJson(Map<String, dynamic> json) =>
      _$HistoryRoundFromJson(json);
}
