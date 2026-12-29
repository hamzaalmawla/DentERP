// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LoginRequest _$LoginRequestFromJson(Map<String, dynamic> json) =>
    _LoginRequest(
      username: json['username'] as String,
      password: json['password'] as String,
    );

Map<String, dynamic> _$LoginRequestToJson(_LoginRequest instance) =>
    <String, dynamic>{
      'username': instance.username,
      'password': instance.password,
    };

_LoginResponse _$LoginResponseFromJson(Map<String, dynamic> json) =>
    _LoginResponse(
      access: json['access'] as String,
      refresh: json['refresh'] as String,
      mustChangePassword: json['must_change_password'] as bool,
      roles: (json['roles'] as List<dynamic>)
          .map((e) => $enumDecode(_$RoleEnumMap, e, unknownValue: Role.unknown))
          .toList(),
    );

Map<String, dynamic> _$LoginResponseToJson(_LoginResponse instance) =>
    <String, dynamic>{
      'access': instance.access,
      'refresh': instance.refresh,
      'must_change_password': instance.mustChangePassword,
      'roles': instance.roles.map((e) => _$RoleEnumMap[e]!).toList(),
    };

const _$RoleEnumMap = {
  Role.dean: 'dean',
  Role.superAdmin: 'super_admin',
  Role.management: 'management',
  Role.reception: 'reception',
  Role.supervisor: 'supervisor',
  Role.student: 'student',
  Role.technician: 'technician',
  Role.unknown: 'unknown',
};

_RefreshRequest _$RefreshRequestFromJson(Map<String, dynamic> json) =>
    _RefreshRequest(refresh: json['refresh'] as String);

Map<String, dynamic> _$RefreshRequestToJson(_RefreshRequest instance) =>
    <String, dynamic>{'refresh': instance.refresh};

_TokenPair _$TokenPairFromJson(Map<String, dynamic> json) => _TokenPair(
  access: json['access'] as String,
  refresh: json['refresh'] as String,
);

Map<String, dynamic> _$TokenPairToJson(_TokenPair instance) =>
    <String, dynamic>{'access': instance.access, 'refresh': instance.refresh};

_ChangePasswordRequest _$ChangePasswordRequestFromJson(
  Map<String, dynamic> json,
) => _ChangePasswordRequest(
  currentPassword: json['current_password'] as String,
  newPassword: json['new_password'] as String,
);

Map<String, dynamic> _$ChangePasswordRequestToJson(
  _ChangePasswordRequest instance,
) => <String, dynamic>{
  'current_password': instance.currentPassword,
  'new_password': instance.newPassword,
};

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  id: (json['id'] as num).toInt(),
  username: json['username'] as String,
  fullNameAr: json['full_name_ar'] as String,
  fullNameEn: json['full_name_en'] as String,
  phone: json['phone'] as String,
  universityId: json['university_id'] as String?,
  roles: (json['roles'] as List<dynamic>)
      .map((e) => $enumDecode(_$RoleEnumMap, e, unknownValue: Role.unknown))
      .toList(),
  activeRole: $enumDecodeNullable(
    _$RoleEnumMap,
    json['active_role'],
    unknownValue: Role.unknown,
  ),
  mustChangePassword: json['must_change_password'] as bool,
  lastLogin: json['last_login'] == null
      ? null
      : DateTime.parse(json['last_login'] as String),
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'id': instance.id,
  'username': instance.username,
  'full_name_ar': instance.fullNameAr,
  'full_name_en': instance.fullNameEn,
  'phone': instance.phone,
  'university_id': instance.universityId,
  'roles': instance.roles.map((e) => _$RoleEnumMap[e]!).toList(),
  'active_role': _$RoleEnumMap[instance.activeRole],
  'must_change_password': instance.mustChangePassword,
  'last_login': instance.lastLogin?.toIso8601String(),
};

_DeviceRequest _$DeviceRequestFromJson(Map<String, dynamic> json) =>
    _DeviceRequest(
      platform: $enumDecode(
        _$DevicePlatformEnumMap,
        json['platform'],
        unknownValue: DevicePlatform.unknown,
      ),
      token: json['token'] as String,
    );

Map<String, dynamic> _$DeviceRequestToJson(_DeviceRequest instance) =>
    <String, dynamic>{
      'platform': _$DevicePlatformEnumMap[instance.platform]!,
      'token': instance.token,
    };

const _$DevicePlatformEnumMap = {
  DevicePlatform.android: 'android',
  DevicePlatform.ios: 'ios',
  DevicePlatform.web: 'web',
  DevicePlatform.unknown: 'unknown',
};

_Device _$DeviceFromJson(Map<String, dynamic> json) => _Device(
  id: (json['id'] as num).toInt(),
  platform: $enumDecode(
    _$DevicePlatformEnumMap,
    json['platform'],
    unknownValue: DevicePlatform.unknown,
  ),
  lastSeen: DateTime.parse(json['last_seen'] as String),
);

Map<String, dynamic> _$DeviceToJson(_Device instance) => <String, dynamic>{
  'id': instance.id,
  'platform': _$DevicePlatformEnumMap[instance.platform]!,
  'last_seen': instance.lastSeen.toIso8601String(),
};
