// @apiJson / @requestJson on a freezed factory is copied to the generated class, where
// json_serializable reads it; the analyzer flags it on a constructor (freezed README).
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';
import 'json_config.dart';

part 'auth.freezed.dart';
part 'auth.g.dart';

/// `LoginRequestRequest`: POST /auth/login/ body.
@freezed
abstract class LoginRequest with _$LoginRequest {
  @requestJson
  const factory LoginRequest({
    required String username,
    required String password,
  }) = _LoginRequest;

  factory LoginRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);
}

/// `LoginResponse`: POST /auth/login/.
@freezed
abstract class LoginResponse with _$LoginResponse {
  @apiJson
  const factory LoginResponse({
    required String access,
    required String refresh,
    required bool mustChangePassword,
    @JsonKey(unknownEnumValue: Role.unknown) required List<Role> roles,
  }) = _LoginResponse;

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
}

/// `RefreshRequestRequest`: POST /auth/refresh/ and /auth/logout/ body.
@freezed
abstract class RefreshRequest with _$RefreshRequest {
  @requestJson
  const factory RefreshRequest({required String refresh}) = _RefreshRequest;

  factory RefreshRequest.fromJson(Map<String, dynamic> json) =>
      _$RefreshRequestFromJson(json);
}

/// `TokenPair`: POST /auth/refresh/ and /me/password/.
@freezed
abstract class TokenPair with _$TokenPair {
  @apiJson
  const factory TokenPair({required String access, required String refresh}) =
      _TokenPair;

  factory TokenPair.fromJson(Map<String, dynamic> json) =>
      _$TokenPairFromJson(json);
}

/// `ChangePasswordRequestRequest`: POST /me/password/ body.
@freezed
abstract class ChangePasswordRequest with _$ChangePasswordRequest {
  @requestJson
  const factory ChangePasswordRequest({
    required String currentPassword,
    required String newPassword,
  }) = _ChangePasswordRequest;

  factory ChangePasswordRequest.fromJson(Map<String, dynamic> json) =>
      _$ChangePasswordRequestFromJson(json);
}

/// `Profile`: GET /me/.
@freezed
abstract class Profile with _$Profile {
  @apiJson
  const factory Profile({
    required int id,
    required String username,
    required String fullNameAr,
    required String fullNameEn,
    required String phone,
    required String? universityId,
    @JsonKey(unknownEnumValue: Role.unknown) required List<Role> roles,
    @JsonKey(unknownEnumValue: Role.unknown) required Role? activeRole,
    required bool mustChangePassword,
    required DateTime? lastLogin,
  }) = _Profile;

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);
}

/// `DeviceRequestRequest`: POST /me/devices/ body.
@freezed
abstract class DeviceRequest with _$DeviceRequest {
  @requestJson
  const factory DeviceRequest({
    @JsonKey(unknownEnumValue: DevicePlatform.unknown)
    required DevicePlatform platform,
    required String token,
  }) = _DeviceRequest;

  factory DeviceRequest.fromJson(Map<String, dynamic> json) =>
      _$DeviceRequestFromJson(json);
}

/// `Device`: POST /me/devices/.
@freezed
abstract class Device with _$Device {
  @apiJson
  const factory Device({
    required int id,
    @JsonKey(unknownEnumValue: DevicePlatform.unknown)
    required DevicePlatform platform,
    required DateTime lastSeen,
  }) = _Device;

  factory Device.fromJson(Map<String, dynamic> json) => _$DeviceFromJson(json);
}
