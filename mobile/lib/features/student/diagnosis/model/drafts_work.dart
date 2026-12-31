import '../../../../core/local_work/local_work.dart';
import 'draft_store.dart';
import 'draft_sync.dart';

/// The diagnosis drafts as [LocalWork]: a draft the server does not have stays at logout and
/// is sent when its student logs in again.
class DiagnosisDraftsWork implements LocalWork {
  const DiagnosisDraftsWork(this._store, this._sync);

  final DiagnosisDraftStore _store;
  final DiagnosisDraftSync _sync;

  @override
  Future<bool> hasUnsent(int userId) => _store.hasNeeded(userId);

  @override
  Future<List<KeptWork>> kept(int userId) async => [
    for (final (:draft, :changedAt) in await _store.needed(userId))
      KeptWork(
        key: 'draft.${draft.diagnosisId}',
        kind: KeptKind.answers,
        place: KeptPlace.diagnosis,
        since: changedAt,
        patientName: draft.patientName,
        delete: () => _store.update(userId, draft.diagnosisId, (_) => null),
      ),
  ];

  @override
  Future<void> deleteFinished() => _store.deleteFinished();

  @override
  Future<void> resume() => _sync.syncAll();
}
