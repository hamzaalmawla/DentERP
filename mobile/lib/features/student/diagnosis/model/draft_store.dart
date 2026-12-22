import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../../core/db/app_database.dart';
import '../../../../shared/models/lookups.dart';
import 'local_draft.dart';

/// The diagnosis drafts on the phone. Every read names the student: a phone can be shared,
/// and a draft is only ever given to the student who wrote it.
abstract class DiagnosisDraftStore {
  Future<LocalDraft?> ofDiagnosis(int studentId, int diagnosisId);

  /// The newest draft for [patientId] that can still be changed.
  Future<LocalDraft?> ofPatient(int studentId, int patientId);

  /// The drafts with answers the server does not have.
  Future<List<LocalDraft>> unsynced(int studentId);

  /// Keeps the answers of [draft]. What the stored draft knows of the server stays, as a
  /// sync may have changed it meanwhile.
  Future<void> saveAnswers(LocalDraft draft, Lookups lookups);

  /// Changes the stored draft in one step, deletes it when [change] gives null, and returns
  /// it; null when there is none.
  Future<LocalDraft?> update(
    int studentId,
    int diagnosisId,
    LocalDraft? Function(LocalDraft draft) change,
  );
}

/// [DiagnosisDraftStore] on the `diagnosis_drafts` drift table. Its transactions run one
/// after the other, so the last change is the one kept.
class DriftDiagnosisDraftStore implements DiagnosisDraftStore {
  DriftDiagnosisDraftStore(this._db, {this._clock = DateTime.now});

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<LocalDraft?> ofDiagnosis(int studentId, int diagnosisId) async =>
      (await _find(studentId, diagnosisId))?.draft;

  @override
  Future<LocalDraft?> ofPatient(int studentId, int patientId) async {
    final rows =
        await (_db.select(_db.diagnosisDrafts)
              ..where((t) => t.patientId.equals(patientId))
              ..orderBy([(t) => OrderingTerm.desc(t.serverDiagnosisId)]))
            .get();
    for (final row in rows) {
      final draft = _read(row, studentId);
      if (draft != null && draft.canEdit) return draft;
    }
    return null;
  }

  @override
  Future<List<LocalDraft>> unsynced(int studentId) async {
    final rows = await (_db.select(
      _db.diagnosisDrafts,
    )..where((t) => t.synced.equals(false))).get();
    return [for (final row in rows) ?_read(row, studentId)];
  }

  @override
  Future<void> saveAnswers(LocalDraft draft, Lookups lookups) =>
      _db.transaction(() async {
        final found = await _find(draft.studentId, draft.diagnosisId);
        final kept = found?.draft ?? draft;
        await _write(
          found?.id,
          kept.copyWith(
            form: draft.form,
            synced: draft.form.sameOnServer(kept.onServer, lookups),
          ),
        );
      });

  @override
  Future<LocalDraft?> update(
    int studentId,
    int diagnosisId,
    LocalDraft? Function(LocalDraft draft) change,
  ) => _db.transaction(() async {
    final found = await _find(studentId, diagnosisId);
    if (found == null) return null;
    final changed = change(found.draft);
    if (changed != null) {
      await _write(found.id, changed);
    } else {
      await (_db.delete(
        _db.diagnosisDrafts,
      )..where((t) => t.id.equals(found.id))).go();
    }
    return changed;
  });

  Future<({int id, LocalDraft draft})?> _find(
    int studentId,
    int diagnosisId,
  ) async {
    final rows = await (_db.select(
      _db.diagnosisDrafts,
    )..where((t) => t.serverDiagnosisId.equals(diagnosisId))).get();
    for (final row in rows) {
      if (_read(row, studentId) case final draft?) {
        return (id: row.id, draft: draft);
      }
    }
    return null;
  }

  Future<void> _write(int? id, LocalDraft draft) async {
    final row = DiagnosisDraftsCompanion(
      patientId: Value(draft.patientId),
      serverDiagnosisId: Value(draft.diagnosisId),
      payload: Value(jsonEncode(draft.toJson())),
      updatedAt: Value(_clock()),
      synced: Value(draft.synced),
    );
    if (id == null) {
      await _db.into(_db.diagnosisDrafts).insert(row);
    } else {
      await (_db.update(
        _db.diagnosisDrafts,
      )..where((t) => t.id.equals(id))).write(row);
    }
  }

  /// The draft of [row]; null when it is another student's, or from a version of the app
  /// this one cannot read (the row is left alone).
  static LocalDraft? _read(DiagnosisDraft row, int studentId) {
    try {
      final json = jsonDecode(row.payload) as Map<String, dynamic>;
      if (json['student_id'] != studentId) return null;
      return LocalDraft.fromJson(json);
    } on Object {
      return null;
    }
  }
}
