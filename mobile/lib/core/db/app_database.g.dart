// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DiagnosisDraftsTable extends DiagnosisDrafts
    with TableInfo<$DiagnosisDraftsTable, DiagnosisDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DiagnosisDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _studentIdMeta = const VerificationMeta(
    'studentId',
  );
  @override
  late final GeneratedColumn<int> studentId = GeneratedColumn<int>(
    'student_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<int> patientId = GeneratedColumn<int>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverDiagnosisIdMeta = const VerificationMeta(
    'serverDiagnosisId',
  );
  @override
  late final GeneratedColumn<int> serverDiagnosisId = GeneratedColumn<int>(
    'server_diagnosis_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    studentId,
    patientId,
    serverDiagnosisId,
    payload,
    updatedAt,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diagnosis_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<DiagnosisDraft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('student_id')) {
      context.handle(
        _studentIdMeta,
        studentId.isAcceptableOrUnknown(data['student_id']!, _studentIdMeta),
      );
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('server_diagnosis_id')) {
      context.handle(
        _serverDiagnosisIdMeta,
        serverDiagnosisId.isAcceptableOrUnknown(
          data['server_diagnosis_id']!,
          _serverDiagnosisIdMeta,
        ),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DiagnosisDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DiagnosisDraft(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      studentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}student_id'],
      ),
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}patient_id'],
      )!,
      serverDiagnosisId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_diagnosis_id'],
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $DiagnosisDraftsTable createAlias(String alias) {
    return $DiagnosisDraftsTable(attachedDatabase, alias);
  }
}

class DiagnosisDraft extends DataClass implements Insertable<DiagnosisDraft> {
  final int id;

  /// Whose draft it is: shown to and sent for this student only. Null for a draft from
  /// version 1 that names none; nobody sees it.
  final int? studentId;

  /// Server id of the patient the diagnosis is for.
  final int patientId;

  /// Server id of the diagnosis once the server draft exists; null before the first sync.
  final int? serverDiagnosisId;

  /// The whole wizard state as JSON.
  final String payload;
  final DateTime updatedAt;

  /// True when [payload] matches what the server has.
  final bool synced;
  const DiagnosisDraft({
    required this.id,
    this.studentId,
    required this.patientId,
    this.serverDiagnosisId,
    required this.payload,
    required this.updatedAt,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || studentId != null) {
      map['student_id'] = Variable<int>(studentId);
    }
    map['patient_id'] = Variable<int>(patientId);
    if (!nullToAbsent || serverDiagnosisId != null) {
      map['server_diagnosis_id'] = Variable<int>(serverDiagnosisId);
    }
    map['payload'] = Variable<String>(payload);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  DiagnosisDraftsCompanion toCompanion(bool nullToAbsent) {
    return DiagnosisDraftsCompanion(
      id: Value(id),
      studentId: studentId == null && nullToAbsent
          ? const Value.absent()
          : Value(studentId),
      patientId: Value(patientId),
      serverDiagnosisId: serverDiagnosisId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverDiagnosisId),
      payload: Value(payload),
      updatedAt: Value(updatedAt),
      synced: Value(synced),
    );
  }

  factory DiagnosisDraft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DiagnosisDraft(
      id: serializer.fromJson<int>(json['id']),
      studentId: serializer.fromJson<int?>(json['studentId']),
      patientId: serializer.fromJson<int>(json['patientId']),
      serverDiagnosisId: serializer.fromJson<int?>(json['serverDiagnosisId']),
      payload: serializer.fromJson<String>(json['payload']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'studentId': serializer.toJson<int?>(studentId),
      'patientId': serializer.toJson<int>(patientId),
      'serverDiagnosisId': serializer.toJson<int?>(serverDiagnosisId),
      'payload': serializer.toJson<String>(payload),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  DiagnosisDraft copyWith({
    int? id,
    Value<int?> studentId = const Value.absent(),
    int? patientId,
    Value<int?> serverDiagnosisId = const Value.absent(),
    String? payload,
    DateTime? updatedAt,
    bool? synced,
  }) => DiagnosisDraft(
    id: id ?? this.id,
    studentId: studentId.present ? studentId.value : this.studentId,
    patientId: patientId ?? this.patientId,
    serverDiagnosisId: serverDiagnosisId.present
        ? serverDiagnosisId.value
        : this.serverDiagnosisId,
    payload: payload ?? this.payload,
    updatedAt: updatedAt ?? this.updatedAt,
    synced: synced ?? this.synced,
  );
  DiagnosisDraft copyWithCompanion(DiagnosisDraftsCompanion data) {
    return DiagnosisDraft(
      id: data.id.present ? data.id.value : this.id,
      studentId: data.studentId.present ? data.studentId.value : this.studentId,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      serverDiagnosisId: data.serverDiagnosisId.present
          ? data.serverDiagnosisId.value
          : this.serverDiagnosisId,
      payload: data.payload.present ? data.payload.value : this.payload,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosisDraft(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('patientId: $patientId, ')
          ..write('serverDiagnosisId: $serverDiagnosisId, ')
          ..write('payload: $payload, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    studentId,
    patientId,
    serverDiagnosisId,
    payload,
    updatedAt,
    synced,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DiagnosisDraft &&
          other.id == this.id &&
          other.studentId == this.studentId &&
          other.patientId == this.patientId &&
          other.serverDiagnosisId == this.serverDiagnosisId &&
          other.payload == this.payload &&
          other.updatedAt == this.updatedAt &&
          other.synced == this.synced);
}

class DiagnosisDraftsCompanion extends UpdateCompanion<DiagnosisDraft> {
  final Value<int> id;
  final Value<int?> studentId;
  final Value<int> patientId;
  final Value<int?> serverDiagnosisId;
  final Value<String> payload;
  final Value<DateTime> updatedAt;
  final Value<bool> synced;
  const DiagnosisDraftsCompanion({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    this.patientId = const Value.absent(),
    this.serverDiagnosisId = const Value.absent(),
    this.payload = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.synced = const Value.absent(),
  });
  DiagnosisDraftsCompanion.insert({
    this.id = const Value.absent(),
    this.studentId = const Value.absent(),
    required int patientId,
    this.serverDiagnosisId = const Value.absent(),
    required String payload,
    required DateTime updatedAt,
    this.synced = const Value.absent(),
  }) : patientId = Value(patientId),
       payload = Value(payload),
       updatedAt = Value(updatedAt);
  static Insertable<DiagnosisDraft> custom({
    Expression<int>? id,
    Expression<int>? studentId,
    Expression<int>? patientId,
    Expression<int>? serverDiagnosisId,
    Expression<String>? payload,
    Expression<DateTime>? updatedAt,
    Expression<bool>? synced,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (studentId != null) 'student_id': studentId,
      if (patientId != null) 'patient_id': patientId,
      if (serverDiagnosisId != null) 'server_diagnosis_id': serverDiagnosisId,
      if (payload != null) 'payload': payload,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (synced != null) 'synced': synced,
    });
  }

  DiagnosisDraftsCompanion copyWith({
    Value<int>? id,
    Value<int?>? studentId,
    Value<int>? patientId,
    Value<int?>? serverDiagnosisId,
    Value<String>? payload,
    Value<DateTime>? updatedAt,
    Value<bool>? synced,
  }) {
    return DiagnosisDraftsCompanion(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      patientId: patientId ?? this.patientId,
      serverDiagnosisId: serverDiagnosisId ?? this.serverDiagnosisId,
      payload: payload ?? this.payload,
      updatedAt: updatedAt ?? this.updatedAt,
      synced: synced ?? this.synced,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (studentId.present) {
      map['student_id'] = Variable<int>(studentId.value);
    }
    if (patientId.present) {
      map['patient_id'] = Variable<int>(patientId.value);
    }
    if (serverDiagnosisId.present) {
      map['server_diagnosis_id'] = Variable<int>(serverDiagnosisId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DiagnosisDraftsCompanion(')
          ..write('id: $id, ')
          ..write('studentId: $studentId, ')
          ..write('patientId: $patientId, ')
          ..write('serverDiagnosisId: $serverDiagnosisId, ')
          ..write('payload: $payload, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }
}

class $UploadQueueTable extends UploadQueue
    with TableInfo<$UploadQueueTable, UploadQueueItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UploadQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<UploadKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<UploadKind>($UploadQueueTable.$converterkind);
  static const VerificationMeta _patientIdMeta = const VerificationMeta(
    'patientId',
  );
  @override
  late final GeneratedColumn<int> patientId = GeneratedColumn<int>(
    'patient_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<UploadState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(UploadState.pending.name),
      ).withConverter<UploadState>($UploadQueueTable.$converterstate);
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _serverMediaIdMeta = const VerificationMeta(
    'serverMediaId',
  );
  @override
  late final GeneratedColumn<int> serverMediaId = GeneratedColumn<int>(
    'server_media_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _releasedMeta = const VerificationMeta(
    'released',
  );
  @override
  late final GeneratedColumn<bool> released = GeneratedColumn<bool>(
    'released',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("released" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    localPath,
    kind,
    patientId,
    owner,
    idempotencyKey,
    state,
    attempts,
    nextAttemptAt,
    serverMediaId,
    released,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'upload_queue';
  @override
  VerificationContext validateIntegrity(
    Insertable<UploadQueueItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('patient_id')) {
      context.handle(
        _patientIdMeta,
        patientId.isAcceptableOrUnknown(data['patient_id']!, _patientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_patientIdMeta);
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('server_media_id')) {
      context.handle(
        _serverMediaIdMeta,
        serverMediaId.isAcceptableOrUnknown(
          data['server_media_id']!,
          _serverMediaIdMeta,
        ),
      );
    }
    if (data.containsKey('released')) {
      context.handle(
        _releasedMeta,
        released.isAcceptableOrUnknown(data['released']!, _releasedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UploadQueueItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UploadQueueItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      ),
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      kind: $UploadQueueTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      patientId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}patient_id'],
      )!,
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      state: $UploadQueueTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      serverMediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_media_id'],
      ),
      released: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}released'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UploadQueueTable createAlias(String alias) {
    return $UploadQueueTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<UploadKind, String, String> $converterkind =
      const EnumNameConverter<UploadKind>(UploadKind.values);
  static JsonTypeConverter2<UploadState, String, String> $converterstate =
      const EnumNameConverter<UploadState>(UploadState.values);
}

class UploadQueueItem extends DataClass implements Insertable<UploadQueueItem> {
  final int id;

  /// Who picked the image: it is shown to and sent as this user only. Null for a row from
  /// version 1, which had no user: it is never sent, shown, counted or deleted.
  final int? userId;

  /// The image file of a version before 3, until it is moved to [UploadImages]; else empty.
  final String localPath;
  final UploadKind kind;
  final int patientId;

  /// What the upload belongs to (for example a diagnosis or a case step) as JSON.
  final String owner;

  /// Sent as the Idempotency-Key header; the same key on every retry.
  final String idempotencyKey;
  final UploadState state;
  final int attempts;

  /// When the background sender may try again (back-off); null means now.
  final DateTime? nextAttemptAt;

  /// The media id the server gave; null until uploaded.
  final int? serverMediaId;

  /// True once nobody needs the row any more: its record was submitted with the image, or
  /// the user took the image off. Logout deletes it. Until then it is unsent work, even
  /// when uploaded, because only this row knows the media id.
  final bool released;
  final DateTime createdAt;
  const UploadQueueItem({
    required this.id,
    this.userId,
    required this.localPath,
    required this.kind,
    required this.patientId,
    required this.owner,
    required this.idempotencyKey,
    required this.state,
    required this.attempts,
    this.nextAttemptAt,
    this.serverMediaId,
    required this.released,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<int>(userId);
    }
    map['local_path'] = Variable<String>(localPath);
    {
      map['kind'] = Variable<String>(
        $UploadQueueTable.$converterkind.toSql(kind),
      );
    }
    map['patient_id'] = Variable<int>(patientId);
    map['owner'] = Variable<String>(owner);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    {
      map['state'] = Variable<String>(
        $UploadQueueTable.$converterstate.toSql(state),
      );
    }
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || serverMediaId != null) {
      map['server_media_id'] = Variable<int>(serverMediaId);
    }
    map['released'] = Variable<bool>(released);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UploadQueueCompanion toCompanion(bool nullToAbsent) {
    return UploadQueueCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      localPath: Value(localPath),
      kind: Value(kind),
      patientId: Value(patientId),
      owner: Value(owner),
      idempotencyKey: Value(idempotencyKey),
      state: Value(state),
      attempts: Value(attempts),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      serverMediaId: serverMediaId == null && nullToAbsent
          ? const Value.absent()
          : Value(serverMediaId),
      released: Value(released),
      createdAt: Value(createdAt),
    );
  }

  factory UploadQueueItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UploadQueueItem(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int?>(json['userId']),
      localPath: serializer.fromJson<String>(json['localPath']),
      kind: $UploadQueueTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      patientId: serializer.fromJson<int>(json['patientId']),
      owner: serializer.fromJson<String>(json['owner']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      state: $UploadQueueTable.$converterstate.fromJson(
        serializer.fromJson<String>(json['state']),
      ),
      attempts: serializer.fromJson<int>(json['attempts']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      serverMediaId: serializer.fromJson<int?>(json['serverMediaId']),
      released: serializer.fromJson<bool>(json['released']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int?>(userId),
      'localPath': serializer.toJson<String>(localPath),
      'kind': serializer.toJson<String>(
        $UploadQueueTable.$converterkind.toJson(kind),
      ),
      'patientId': serializer.toJson<int>(patientId),
      'owner': serializer.toJson<String>(owner),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'state': serializer.toJson<String>(
        $UploadQueueTable.$converterstate.toJson(state),
      ),
      'attempts': serializer.toJson<int>(attempts),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'serverMediaId': serializer.toJson<int?>(serverMediaId),
      'released': serializer.toJson<bool>(released),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  UploadQueueItem copyWith({
    int? id,
    Value<int?> userId = const Value.absent(),
    String? localPath,
    UploadKind? kind,
    int? patientId,
    String? owner,
    String? idempotencyKey,
    UploadState? state,
    int? attempts,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<int?> serverMediaId = const Value.absent(),
    bool? released,
    DateTime? createdAt,
  }) => UploadQueueItem(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    localPath: localPath ?? this.localPath,
    kind: kind ?? this.kind,
    patientId: patientId ?? this.patientId,
    owner: owner ?? this.owner,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    state: state ?? this.state,
    attempts: attempts ?? this.attempts,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    serverMediaId: serverMediaId.present
        ? serverMediaId.value
        : this.serverMediaId,
    released: released ?? this.released,
    createdAt: createdAt ?? this.createdAt,
  );
  UploadQueueItem copyWithCompanion(UploadQueueCompanion data) {
    return UploadQueueItem(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      kind: data.kind.present ? data.kind.value : this.kind,
      patientId: data.patientId.present ? data.patientId.value : this.patientId,
      owner: data.owner.present ? data.owner.value : this.owner,
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      state: data.state.present ? data.state.value : this.state,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      serverMediaId: data.serverMediaId.present
          ? data.serverMediaId.value
          : this.serverMediaId,
      released: data.released.present ? data.released.value : this.released,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UploadQueueItem(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('localPath: $localPath, ')
          ..write('kind: $kind, ')
          ..write('patientId: $patientId, ')
          ..write('owner: $owner, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('serverMediaId: $serverMediaId, ')
          ..write('released: $released, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    localPath,
    kind,
    patientId,
    owner,
    idempotencyKey,
    state,
    attempts,
    nextAttemptAt,
    serverMediaId,
    released,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UploadQueueItem &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.localPath == this.localPath &&
          other.kind == this.kind &&
          other.patientId == this.patientId &&
          other.owner == this.owner &&
          other.idempotencyKey == this.idempotencyKey &&
          other.state == this.state &&
          other.attempts == this.attempts &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.serverMediaId == this.serverMediaId &&
          other.released == this.released &&
          other.createdAt == this.createdAt);
}

class UploadQueueCompanion extends UpdateCompanion<UploadQueueItem> {
  final Value<int> id;
  final Value<int?> userId;
  final Value<String> localPath;
  final Value<UploadKind> kind;
  final Value<int> patientId;
  final Value<String> owner;
  final Value<String> idempotencyKey;
  final Value<UploadState> state;
  final Value<int> attempts;
  final Value<DateTime?> nextAttemptAt;
  final Value<int?> serverMediaId;
  final Value<bool> released;
  final Value<DateTime> createdAt;
  const UploadQueueCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.localPath = const Value.absent(),
    this.kind = const Value.absent(),
    this.patientId = const Value.absent(),
    this.owner = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.serverMediaId = const Value.absent(),
    this.released = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UploadQueueCompanion.insert({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    required String localPath,
    required UploadKind kind,
    required int patientId,
    required String owner,
    required String idempotencyKey,
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.serverMediaId = const Value.absent(),
    this.released = const Value.absent(),
    required DateTime createdAt,
  }) : localPath = Value(localPath),
       kind = Value(kind),
       patientId = Value(patientId),
       owner = Value(owner),
       idempotencyKey = Value(idempotencyKey),
       createdAt = Value(createdAt);
  static Insertable<UploadQueueItem> custom({
    Expression<int>? id,
    Expression<int>? userId,
    Expression<String>? localPath,
    Expression<String>? kind,
    Expression<int>? patientId,
    Expression<String>? owner,
    Expression<String>? idempotencyKey,
    Expression<String>? state,
    Expression<int>? attempts,
    Expression<DateTime>? nextAttemptAt,
    Expression<int>? serverMediaId,
    Expression<bool>? released,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (localPath != null) 'local_path': localPath,
      if (kind != null) 'kind': kind,
      if (patientId != null) 'patient_id': patientId,
      if (owner != null) 'owner': owner,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (state != null) 'state': state,
      if (attempts != null) 'attempts': attempts,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (serverMediaId != null) 'server_media_id': serverMediaId,
      if (released != null) 'released': released,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UploadQueueCompanion copyWith({
    Value<int>? id,
    Value<int?>? userId,
    Value<String>? localPath,
    Value<UploadKind>? kind,
    Value<int>? patientId,
    Value<String>? owner,
    Value<String>? idempotencyKey,
    Value<UploadState>? state,
    Value<int>? attempts,
    Value<DateTime?>? nextAttemptAt,
    Value<int?>? serverMediaId,
    Value<bool>? released,
    Value<DateTime>? createdAt,
  }) {
    return UploadQueueCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      localPath: localPath ?? this.localPath,
      kind: kind ?? this.kind,
      patientId: patientId ?? this.patientId,
      owner: owner ?? this.owner,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      state: state ?? this.state,
      attempts: attempts ?? this.attempts,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      serverMediaId: serverMediaId ?? this.serverMediaId,
      released: released ?? this.released,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $UploadQueueTable.$converterkind.toSql(kind.value),
      );
    }
    if (patientId.present) {
      map['patient_id'] = Variable<int>(patientId.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $UploadQueueTable.$converterstate.toSql(state.value),
      );
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (serverMediaId.present) {
      map['server_media_id'] = Variable<int>(serverMediaId.value);
    }
    if (released.present) {
      map['released'] = Variable<bool>(released.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UploadQueueCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('localPath: $localPath, ')
          ..write('kind: $kind, ')
          ..write('patientId: $patientId, ')
          ..write('owner: $owner, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('serverMediaId: $serverMediaId, ')
          ..write('released: $released, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $UploadImagesTable extends UploadImages
    with TableInfo<$UploadImagesTable, UploadImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UploadImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uploadIdMeta = const VerificationMeta(
    'uploadId',
  );
  @override
  late final GeneratedColumn<int> uploadId = GeneratedColumn<int>(
    'upload_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [uploadId, bytes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'upload_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<UploadImage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('upload_id')) {
      context.handle(
        _uploadIdMeta,
        uploadId.isAcceptableOrUnknown(data['upload_id']!, _uploadIdMeta),
      );
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uploadId};
  @override
  UploadImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UploadImage(
      uploadId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}upload_id'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
    );
  }

  @override
  $UploadImagesTable createAlias(String alias) {
    return $UploadImagesTable(attachedDatabase, alias);
  }
}

class UploadImage extends DataClass implements Insertable<UploadImage> {
  /// The id of the [UploadQueue] row.
  final int uploadId;
  final Uint8List bytes;
  const UploadImage({required this.uploadId, required this.bytes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['upload_id'] = Variable<int>(uploadId);
    map['bytes'] = Variable<Uint8List>(bytes);
    return map;
  }

  UploadImagesCompanion toCompanion(bool nullToAbsent) {
    return UploadImagesCompanion(
      uploadId: Value(uploadId),
      bytes: Value(bytes),
    );
  }

  factory UploadImage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UploadImage(
      uploadId: serializer.fromJson<int>(json['uploadId']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uploadId': serializer.toJson<int>(uploadId),
      'bytes': serializer.toJson<Uint8List>(bytes),
    };
  }

  UploadImage copyWith({int? uploadId, Uint8List? bytes}) => UploadImage(
    uploadId: uploadId ?? this.uploadId,
    bytes: bytes ?? this.bytes,
  );
  UploadImage copyWithCompanion(UploadImagesCompanion data) {
    return UploadImage(
      uploadId: data.uploadId.present ? data.uploadId.value : this.uploadId,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UploadImage(')
          ..write('uploadId: $uploadId, ')
          ..write('bytes: $bytes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(uploadId, $driftBlobEquality.hash(bytes));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UploadImage &&
          other.uploadId == this.uploadId &&
          $driftBlobEquality.equals(other.bytes, this.bytes));
}

class UploadImagesCompanion extends UpdateCompanion<UploadImage> {
  final Value<int> uploadId;
  final Value<Uint8List> bytes;
  const UploadImagesCompanion({
    this.uploadId = const Value.absent(),
    this.bytes = const Value.absent(),
  });
  UploadImagesCompanion.insert({
    this.uploadId = const Value.absent(),
    required Uint8List bytes,
  }) : bytes = Value(bytes);
  static Insertable<UploadImage> custom({
    Expression<int>? uploadId,
    Expression<Uint8List>? bytes,
  }) {
    return RawValuesInsertable({
      if (uploadId != null) 'upload_id': uploadId,
      if (bytes != null) 'bytes': bytes,
    });
  }

  UploadImagesCompanion copyWith({
    Value<int>? uploadId,
    Value<Uint8List>? bytes,
  }) {
    return UploadImagesCompanion(
      uploadId: uploadId ?? this.uploadId,
      bytes: bytes ?? this.bytes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uploadId.present) {
      map['upload_id'] = Variable<int>(uploadId.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UploadImagesCompanion(')
          ..write('uploadId: $uploadId, ')
          ..write('bytes: $bytes')
          ..write(')'))
        .toString();
  }
}

class $CachedLookupsTable extends CachedLookups
    with TableInfo<$CachedLookupsTable, CachedLookup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedLookupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, version, payload, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_lookups';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedLookup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  CachedLookup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedLookup(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CachedLookupsTable createAlias(String alias) {
    return $CachedLookupsTable(attachedDatabase, alias);
  }
}

class CachedLookup extends DataClass implements Insertable<CachedLookup> {
  final String key;

  /// The server's ETag or version number; null when the server sent none.
  final String? version;
  final String payload;
  final DateTime fetchedAt;
  const CachedLookup({
    required this.key,
    this.version,
    required this.payload,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || version != null) {
      map['version'] = Variable<String>(version);
    }
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CachedLookupsCompanion toCompanion(bool nullToAbsent) {
    return CachedLookupsCompanion(
      key: Value(key),
      version: version == null && nullToAbsent
          ? const Value.absent()
          : Value(version),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CachedLookup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedLookup(
      key: serializer.fromJson<String>(json['key']),
      version: serializer.fromJson<String?>(json['version']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'version': serializer.toJson<String?>(version),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CachedLookup copyWith({
    String? key,
    Value<String?> version = const Value.absent(),
    String? payload,
    DateTime? fetchedAt,
  }) => CachedLookup(
    key: key ?? this.key,
    version: version.present ? version.value : this.version,
    payload: payload ?? this.payload,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CachedLookup copyWithCompanion(CachedLookupsCompanion data) {
    return CachedLookup(
      key: data.key.present ? data.key.value : this.key,
      version: data.version.present ? data.version.value : this.version,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedLookup(')
          ..write('key: $key, ')
          ..write('version: $version, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, version, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedLookup &&
          other.key == this.key &&
          other.version == this.version &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class CachedLookupsCompanion extends UpdateCompanion<CachedLookup> {
  final Value<String> key;
  final Value<String?> version;
  final Value<String> payload;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CachedLookupsCompanion({
    this.key = const Value.absent(),
    this.version = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedLookupsCompanion.insert({
    required String key,
    this.version = const Value.absent(),
    required String payload,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       payload = Value(payload),
       fetchedAt = Value(fetchedAt);
  static Insertable<CachedLookup> custom({
    Expression<String>? key,
    Expression<String>? version,
    Expression<String>? payload,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (version != null) 'version': version,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedLookupsCompanion copyWith({
    Value<String>? key,
    Value<String?>? version,
    Value<String>? payload,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CachedLookupsCompanion(
      key: key ?? this.key,
      version: version ?? this.version,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedLookupsCompanion(')
          ..write('key: $key, ')
          ..write('version: $version, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DiagnosisDraftsTable diagnosisDrafts = $DiagnosisDraftsTable(
    this,
  );
  late final $UploadQueueTable uploadQueue = $UploadQueueTable(this);
  late final $UploadImagesTable uploadImages = $UploadImagesTable(this);
  late final $CachedLookupsTable cachedLookups = $CachedLookupsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    diagnosisDrafts,
    uploadQueue,
    uploadImages,
    cachedLookups,
  ];
}

typedef $$DiagnosisDraftsTableCreateCompanionBuilder =
    DiagnosisDraftsCompanion Function({
      Value<int> id,
      Value<int?> studentId,
      required int patientId,
      Value<int?> serverDiagnosisId,
      required String payload,
      required DateTime updatedAt,
      Value<bool> synced,
    });
typedef $$DiagnosisDraftsTableUpdateCompanionBuilder =
    DiagnosisDraftsCompanion Function({
      Value<int> id,
      Value<int?> studentId,
      Value<int> patientId,
      Value<int?> serverDiagnosisId,
      Value<String> payload,
      Value<DateTime> updatedAt,
      Value<bool> synced,
    });

class $$DiagnosisDraftsTableFilterComposer
    extends Composer<_$AppDatabase, $DiagnosisDraftsTable> {
  $$DiagnosisDraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverDiagnosisId => $composableBuilder(
    column: $table.serverDiagnosisId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DiagnosisDraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $DiagnosisDraftsTable> {
  $$DiagnosisDraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get studentId => $composableBuilder(
    column: $table.studentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverDiagnosisId => $composableBuilder(
    column: $table.serverDiagnosisId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DiagnosisDraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DiagnosisDraftsTable> {
  $$DiagnosisDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get studentId =>
      $composableBuilder(column: $table.studentId, builder: (column) => column);

  GeneratedColumn<int> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<int> get serverDiagnosisId => $composableBuilder(
    column: $table.serverDiagnosisId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$DiagnosisDraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DiagnosisDraftsTable,
          DiagnosisDraft,
          $$DiagnosisDraftsTableFilterComposer,
          $$DiagnosisDraftsTableOrderingComposer,
          $$DiagnosisDraftsTableAnnotationComposer,
          $$DiagnosisDraftsTableCreateCompanionBuilder,
          $$DiagnosisDraftsTableUpdateCompanionBuilder,
          (
            DiagnosisDraft,
            BaseReferences<
              _$AppDatabase,
              $DiagnosisDraftsTable,
              DiagnosisDraft
            >,
          ),
          DiagnosisDraft,
          PrefetchHooks Function()
        > {
  $$DiagnosisDraftsTableTableManager(
    _$AppDatabase db,
    $DiagnosisDraftsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DiagnosisDraftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DiagnosisDraftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DiagnosisDraftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> studentId = const Value.absent(),
                Value<int> patientId = const Value.absent(),
                Value<int?> serverDiagnosisId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> synced = const Value.absent(),
              }) => DiagnosisDraftsCompanion(
                id: id,
                studentId: studentId,
                patientId: patientId,
                serverDiagnosisId: serverDiagnosisId,
                payload: payload,
                updatedAt: updatedAt,
                synced: synced,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> studentId = const Value.absent(),
                required int patientId,
                Value<int?> serverDiagnosisId = const Value.absent(),
                required String payload,
                required DateTime updatedAt,
                Value<bool> synced = const Value.absent(),
              }) => DiagnosisDraftsCompanion.insert(
                id: id,
                studentId: studentId,
                patientId: patientId,
                serverDiagnosisId: serverDiagnosisId,
                payload: payload,
                updatedAt: updatedAt,
                synced: synced,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DiagnosisDraftsTable, DiagnosisDraft>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DiagnosisDraftsTable,
                    DiagnosisDraft
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DiagnosisDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DiagnosisDraftsTable,
      DiagnosisDraft,
      $$DiagnosisDraftsTableFilterComposer,
      $$DiagnosisDraftsTableOrderingComposer,
      $$DiagnosisDraftsTableAnnotationComposer,
      $$DiagnosisDraftsTableCreateCompanionBuilder,
      $$DiagnosisDraftsTableUpdateCompanionBuilder,
      (
        DiagnosisDraft,
        BaseReferences<_$AppDatabase, $DiagnosisDraftsTable, DiagnosisDraft>,
      ),
      DiagnosisDraft,
      PrefetchHooks Function()
    >;
typedef $$UploadQueueTableCreateCompanionBuilder =
    UploadQueueCompanion Function({
      Value<int> id,
      Value<int?> userId,
      required String localPath,
      required UploadKind kind,
      required int patientId,
      required String owner,
      required String idempotencyKey,
      Value<UploadState> state,
      Value<int> attempts,
      Value<DateTime?> nextAttemptAt,
      Value<int?> serverMediaId,
      Value<bool> released,
      required DateTime createdAt,
    });
typedef $$UploadQueueTableUpdateCompanionBuilder =
    UploadQueueCompanion Function({
      Value<int> id,
      Value<int?> userId,
      Value<String> localPath,
      Value<UploadKind> kind,
      Value<int> patientId,
      Value<String> owner,
      Value<String> idempotencyKey,
      Value<UploadState> state,
      Value<int> attempts,
      Value<DateTime?> nextAttemptAt,
      Value<int?> serverMediaId,
      Value<bool> released,
      Value<DateTime> createdAt,
    });

class $$UploadQueueTableFilterComposer
    extends Composer<_$AppDatabase, $UploadQueueTable> {
  $$UploadQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<UploadKind, UploadKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<UploadState, UploadState, String> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverMediaId => $composableBuilder(
    column: $table.serverMediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get released => $composableBuilder(
    column: $table.released,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UploadQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $UploadQueueTable> {
  $$UploadQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get patientId => $composableBuilder(
    column: $table.patientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverMediaId => $composableBuilder(
    column: $table.serverMediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get released => $composableBuilder(
    column: $table.released,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UploadQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $UploadQueueTable> {
  $$UploadQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<UploadKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get patientId =>
      $composableBuilder(column: $table.patientId, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<UploadState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverMediaId => $composableBuilder(
    column: $table.serverMediaId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get released =>
      $composableBuilder(column: $table.released, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UploadQueueTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UploadQueueTable,
          UploadQueueItem,
          $$UploadQueueTableFilterComposer,
          $$UploadQueueTableOrderingComposer,
          $$UploadQueueTableAnnotationComposer,
          $$UploadQueueTableCreateCompanionBuilder,
          $$UploadQueueTableUpdateCompanionBuilder,
          (
            UploadQueueItem,
            BaseReferences<_$AppDatabase, $UploadQueueTable, UploadQueueItem>,
          ),
          UploadQueueItem,
          PrefetchHooks Function()
        > {
  $$UploadQueueTableTableManager(_$AppDatabase db, $UploadQueueTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UploadQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UploadQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UploadQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> userId = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<UploadKind> kind = const Value.absent(),
                Value<int> patientId = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<UploadState> state = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<int?> serverMediaId = const Value.absent(),
                Value<bool> released = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => UploadQueueCompanion(
                id: id,
                userId: userId,
                localPath: localPath,
                kind: kind,
                patientId: patientId,
                owner: owner,
                idempotencyKey: idempotencyKey,
                state: state,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                serverMediaId: serverMediaId,
                released: released,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> userId = const Value.absent(),
                required String localPath,
                required UploadKind kind,
                required int patientId,
                required String owner,
                required String idempotencyKey,
                Value<UploadState> state = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<int?> serverMediaId = const Value.absent(),
                Value<bool> released = const Value.absent(),
                required DateTime createdAt,
              }) => UploadQueueCompanion.insert(
                id: id,
                userId: userId,
                localPath: localPath,
                kind: kind,
                patientId: patientId,
                owner: owner,
                idempotencyKey: idempotencyKey,
                state: state,
                attempts: attempts,
                nextAttemptAt: nextAttemptAt,
                serverMediaId: serverMediaId,
                released: released,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UploadQueueTable, UploadQueueItem>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UploadQueueTable,
                    UploadQueueItem
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UploadQueueTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UploadQueueTable,
      UploadQueueItem,
      $$UploadQueueTableFilterComposer,
      $$UploadQueueTableOrderingComposer,
      $$UploadQueueTableAnnotationComposer,
      $$UploadQueueTableCreateCompanionBuilder,
      $$UploadQueueTableUpdateCompanionBuilder,
      (
        UploadQueueItem,
        BaseReferences<_$AppDatabase, $UploadQueueTable, UploadQueueItem>,
      ),
      UploadQueueItem,
      PrefetchHooks Function()
    >;
typedef $$UploadImagesTableCreateCompanionBuilder =
    UploadImagesCompanion Function({
      Value<int> uploadId,
      required Uint8List bytes,
    });
typedef $$UploadImagesTableUpdateCompanionBuilder =
    UploadImagesCompanion Function({
      Value<int> uploadId,
      Value<Uint8List> bytes,
    });

class $$UploadImagesTableFilterComposer
    extends Composer<_$AppDatabase, $UploadImagesTable> {
  $$UploadImagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get uploadId => $composableBuilder(
    column: $table.uploadId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UploadImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $UploadImagesTable> {
  $$UploadImagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get uploadId => $composableBuilder(
    column: $table.uploadId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UploadImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UploadImagesTable> {
  $$UploadImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get uploadId =>
      $composableBuilder(column: $table.uploadId, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);
}

class $$UploadImagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UploadImagesTable,
          UploadImage,
          $$UploadImagesTableFilterComposer,
          $$UploadImagesTableOrderingComposer,
          $$UploadImagesTableAnnotationComposer,
          $$UploadImagesTableCreateCompanionBuilder,
          $$UploadImagesTableUpdateCompanionBuilder,
          (
            UploadImage,
            BaseReferences<_$AppDatabase, $UploadImagesTable, UploadImage>,
          ),
          UploadImage,
          PrefetchHooks Function()
        > {
  $$UploadImagesTableTableManager(_$AppDatabase db, $UploadImagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UploadImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UploadImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UploadImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> uploadId = const Value.absent(),
            Value<Uint8List> bytes = const Value.absent(),
          }) => UploadImagesCompanion(uploadId: uploadId, bytes: bytes),
          createCompanionCallback: ({
            Value<int> uploadId = const Value.absent(),
            required Uint8List bytes,
          }) => UploadImagesCompanion.insert(uploadId: uploadId, bytes: bytes),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UploadImagesTable, UploadImage>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UploadImagesTable,
                    UploadImage
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UploadImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UploadImagesTable,
      UploadImage,
      $$UploadImagesTableFilterComposer,
      $$UploadImagesTableOrderingComposer,
      $$UploadImagesTableAnnotationComposer,
      $$UploadImagesTableCreateCompanionBuilder,
      $$UploadImagesTableUpdateCompanionBuilder,
      (
        UploadImage,
        BaseReferences<_$AppDatabase, $UploadImagesTable, UploadImage>,
      ),
      UploadImage,
      PrefetchHooks Function()
    >;
typedef $$CachedLookupsTableCreateCompanionBuilder =
    CachedLookupsCompanion Function({
      required String key,
      Value<String?> version,
      required String payload,
      required DateTime fetchedAt,
      Value<int> rowid,
    });
typedef $$CachedLookupsTableUpdateCompanionBuilder =
    CachedLookupsCompanion Function({
      Value<String> key,
      Value<String?> version,
      Value<String> payload,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$CachedLookupsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedLookupsTable> {
  $$CachedLookupsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedLookupsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedLookupsTable> {
  $$CachedLookupsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedLookupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedLookupsTable> {
  $$CachedLookupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CachedLookupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedLookupsTable,
          CachedLookup,
          $$CachedLookupsTableFilterComposer,
          $$CachedLookupsTableOrderingComposer,
          $$CachedLookupsTableAnnotationComposer,
          $$CachedLookupsTableCreateCompanionBuilder,
          $$CachedLookupsTableUpdateCompanionBuilder,
          (
            CachedLookup,
            BaseReferences<_$AppDatabase, $CachedLookupsTable, CachedLookup>,
          ),
          CachedLookup,
          PrefetchHooks Function()
        > {
  $$CachedLookupsTableTableManager(_$AppDatabase db, $CachedLookupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedLookupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedLookupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedLookupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String?> version = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedLookupsCompanion(
                key: key,
                version: version,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                Value<String?> version = const Value.absent(),
                required String payload,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedLookupsCompanion.insert(
                key: key,
                version: version,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedLookupsTable, CachedLookup>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedLookupsTable,
                    CachedLookup
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedLookupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedLookupsTable,
      CachedLookup,
      $$CachedLookupsTableFilterComposer,
      $$CachedLookupsTableOrderingComposer,
      $$CachedLookupsTableAnnotationComposer,
      $$CachedLookupsTableCreateCompanionBuilder,
      $$CachedLookupsTableUpdateCompanionBuilder,
      (
        CachedLookup,
        BaseReferences<_$AppDatabase, $CachedLookupsTable, CachedLookup>,
      ),
      CachedLookup,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DiagnosisDraftsTableTableManager get diagnosisDrafts =>
      $$DiagnosisDraftsTableTableManager(_db, _db.diagnosisDrafts);
  $$UploadQueueTableTableManager get uploadQueue =>
      $$UploadQueueTableTableManager(_db, _db.uploadQueue);
  $$UploadImagesTableTableManager get uploadImages =>
      $$UploadImagesTableTableManager(_db, _db.uploadImages);
  $$CachedLookupsTableTableManager get cachedLookups =>
      $$CachedLookupsTableTableManager(_db, _db.cachedLookups);
}
