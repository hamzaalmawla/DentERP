import 'dart:async';

import '../../../../core/api/api_error.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/models/patients.dart';
import 'diagnosis_form.dart';
import 'diagnosis_repository.dart';
import 'draft_store.dart';
import 'local_draft.dart';

/// Whether [error] means there was no usable answer: no connection, no answer in time, or
/// a server fault. Anything else is the server refusing the request.
bool isOfflineError(ApiError error) => const {
  ApiError.networkError,
  ApiError.timeout,
  ApiError.serverError,
}.contains(error.code);

/// What happened to one diagnosis' draft on its way to the server.
sealed class DraftSyncEvent {
  const DraftSyncEvent(this.diagnosisId);

  final int diagnosisId;
}

final class DraftSending extends DraftSyncEvent {
  const DraftSending(super.diagnosisId);
}

/// The server answered: [draft] is what the phone has now. [replacedNow] when the server's
/// draft was newer and took the place of the answers.
final class DraftSynced extends DraftSyncEvent {
  DraftSynced(this.draft, {this.replacedNow = false})
    : super(draft.diagnosisId);

  final LocalDraft draft;
  final bool replacedNow;
}

/// It did not work; the draft stays on the phone.
final class DraftSyncFailed extends DraftSyncEvent {
  const DraftSyncFailed(super.diagnosisId, this.error);

  final ApiError error;
}

/// The answer to [DiagnosisDraftSync.submit].
sealed class DraftSubmission {
  const DraftSubmission();
}

final class DraftSubmitted extends DraftSubmission {
  const DraftSubmitted(this.diagnosis);

  final Diagnosis diagnosis;
}

/// Not submitted: the server's draft is newer, and [draft] holds it.
final class DraftOutdated extends DraftSubmission {
  const DraftOutdated(this.draft);

  final LocalDraft draft;
}

/// Sends the drafts on the phone to the server (ST-05, NFR-10). It lives as long as the
/// app, so closing the wizard does not stop it, and does one thing at a time.
///
/// Each time it first reads the server's draft: one that changed since the phone last saw
/// it wins ([LocalDraft.reconciledWith]), and answers that arrived although their reply was
/// lost are recognised, so nothing is sent twice as new.
class DiagnosisDraftSync {
  DiagnosisDraftSync({
    required this._repository,
    required this._store,
    required this._lookups,
    required this._studentId,
    required this._releaseXrays,
    required this._delay,
    this._retryDelay = const Duration(seconds: 30),
  });

  static const _longestRetry = Duration(minutes: 10);

  final DiagnosisRepository _repository;
  final DiagnosisDraftStore _store;
  final Future<Lookups> Function() _lookups;

  /// The student who is logged in now; null when that is not known.
  final Future<int?> Function() _studentId;

  /// Tells the upload queue which uploaded X-rays the phone need not keep any more.
  final Future<void> Function(List<int> mediaIds) _releaseXrays;

  /// How long the student must have stopped changing a draft before it is sent.
  final Duration _delay;
  final Duration _retryDelay;

  final _events = StreamController<DraftSyncEvent>.broadcast();
  final _waiting = <int, Timer>{};
  Timer? _retry;
  int _failures = 0;
  Future<void> _tail = Future.value();
  bool _disposed = false;

  Stream<DraftSyncEvent> get events => _events.stream;

  /// Sends the draft of [diagnosisId] once the student pauses.
  void changed(int diagnosisId) {
    if (_disposed) return;
    _waiting[diagnosisId]?.cancel();
    _waiting[diagnosisId] = Timer(_delay, () => syncNow(diagnosisId).ignore());
  }

  /// Sends the draft of [diagnosisId], when the server does not have it yet.
  Future<void> syncNow(int diagnosisId) {
    _waiting.remove(diagnosisId)?.cancel();
    return _inTurn(() => _sync(diagnosisId));
  }

  /// Sends every draft that waits, once the wizard that starts this has opened.
  void syncAllSoon() => _syncAllAfter(_delay);

  /// Sends every draft of the logged-in student that waits (the connection is back).
  Future<void> syncAll() async {
    _retry?.cancel();
    final List<LocalDraft> drafts;
    try {
      final studentId = await _studentId();
      if (studentId == null) return;
      drafts = await _store.unsynced(studentId);
    } on Object {
      return; // Nothing can be read, so nothing waits.
    }
    for (final draft in drafts) {
      await syncNow(draft.diagnosisId);
    }
  }

  Future<void> _sync(int diagnosisId) async {
    if (_disposed) return;
    try {
      final studentId = await _studentId();
      if (studentId == null) return;
      var draft = await _store.ofDiagnosis(studentId, diagnosisId);
      if (draft == null) return;
      var replacedNow = false;
      if (!draft.synced) {
        _emit(DraftSending(diagnosisId));
        final lookups = await _lookups();
        final server = await _repository.diagnosis(diagnosisId);
        final before = draft.replaced;
        draft = await _change(
          draft,
          (now) => now.reconciledWith(server, lookups),
        );
        replacedNow = draft.replaced && !before;
        if (!draft.synced) draft = await _save(draft, lookups);
        if (!draft.canEdit) _release(server, draft.form);
      }
      _failures = 0;
      _emit(DraftSynced(draft, replacedNow: replacedNow));
    } on ApiError catch (error) {
      _emit(DraftSyncFailed(diagnosisId, error));
      if (isOfflineError(error)) _retryLater();
    } on Object {
      _emit(DraftSyncFailed(diagnosisId, const ApiError(code: ApiError.unknown)));
    }
  }

  /// Saves the answers of [draft] on the server. They are marked as sent first: the reply
  /// can be lost, or the app closed before it comes.
  Future<LocalDraft> _save(LocalDraft draft, Lookups lookups) async {
    final form = draft.form;
    final sending = await _change(draft, (now) => now.copyWith(sent: form));
    final saved = await _repository.save(
      draft.diagnosisId,
      form.toRequest(lookups),
    );
    return _change(sending, (now) => now.savedAs(saved, form, lookups));
  }

  /// Sends the answers of [draft] and submits them to [supervisorId] (ST-06). Throws the
  /// `ApiError` of a failure; the draft then stays on the phone. A submission whose reply
  /// was lost is recognised on the next try.
  Future<DraftSubmission> submit(LocalDraft draft, int supervisorId) =>
      _inTurn(() async {
        final id = draft.diagnosisId;
        final lookups = await _lookups();
        final server = await _repository.diagnosis(id);
        final now = await _change(
          draft,
          (now) => now
              .copyWith(form: draft.form)
              .reconciledWith(server, lookups),
        );
        if (!now.canEdit) _release(server, now.form);
        if (!now.form.sameOnServer(draft.form, lookups)) {
          return DraftOutdated(now);
        }
        if (!now.canEdit) {
          await _forget(now);
          return now.status == DiagnosisStatus.submitted
              ? DraftSubmitted(server)
              : DraftOutdated(now);
        }
        _emit(DraftSynced(await _save(now, lookups)));
        final submitted = await _repository.submit(id, supervisorId);
        _release(submitted, now.form);
        await _forget(now.copyWith(status: submitted.status));
        return DraftSubmitted(submitted);
      });

  /// The diagnosis that [load] reads from the server, with the answers of [studentId] on
  /// the phone when they are still the newer ones. It is read in turn, never while a draft
  /// is being sent: an older copy of the server's draft would undo what was just sent.
  Future<LocalDraft> open(
    int? studentId,
    Future<(Diagnosis, PatientRecord)> Function() load,
    Lookups lookups,
  ) => _inTurn(() async {
    final (server, patient) = await load();
    final fresh = LocalDraft.ofServer(server, patient);
    if (studentId == null) return fresh;
    final draft = await _opened(studentId, server, fresh, lookups) ?? fresh;
    if (!draft.canEdit) _release(server, draft.form);
    return draft;
  });

  /// The submitted (or approved) diagnosis [server] has its X-rays, and those the student
  /// took off [form] are not wanted: the upload queue need not keep either. An X-ray that
  /// is not on it stays, as the diagnosis can be returned.
  void _release(Diagnosis server, DiagnosisForm form) => _releaseXrays([
    ...server.xrayMediaIds,
    ...form.removedMediaIds,
  ]).ignore();

  /// The stored draft of diagnosis [server], brought up to date with it; null when the
  /// phone has none for [studentId] or cannot read it.
  Future<LocalDraft?> _opened(
    int studentId,
    Diagnosis server,
    LocalDraft fresh,
    Lookups lookups,
  ) async {
    try {
      final draft = await _store.update(
        studentId,
        server.id,
        (now) => now
            .reconciledWith(server, lookups)
            .copyWith(patientName: fresh.patientName, alerts: fresh.alerts),
      );
      if (draft != null && !draft.canEdit && !draft.replaced) {
        await _forget(draft);
      }
      return draft;
    } on Object {
      return null;
    }
  }

  /// The student has read that their answers were replaced.
  Future<void> replacementRead(LocalDraft draft) async {
    final now = await _change(draft, (now) => now.copyWith(replaced: false));
    if (!now.canEdit) await _forget(now);
  }

  /// Takes the finished [draft] off the phone. The X-rays the student took off are kept
  /// until it is approved: the upload queue would bring them back after a return.
  Future<void> _forget(LocalDraft draft) async {
    try {
      await _store.update(
        draft.studentId,
        draft.diagnosisId,
        (now) =>
            now.form.removedMediaIds.isEmpty ||
                draft.status == DiagnosisStatus.approved
            ? null
            : now.copyWith(status: draft.status, synced: true),
      );
    } on Object {
      // It is only cleaning up; the next opening tries again.
    }
  }

  /// [change] on the stored draft, or on [draft] itself when the phone could not store it.
  Future<LocalDraft> _change(
    LocalDraft draft,
    LocalDraft Function(LocalDraft now) change,
  ) async {
    try {
      final stored = await _store.update(
        draft.studentId,
        draft.diagnosisId,
        change,
      );
      if (stored != null) return stored;
    } on Object {
      // Below.
    }
    return change(draft);
  }

  void _retryLater() {
    if (_disposed) return;
    final wait = _retryDelay * (1 << _failures.clamp(0, 5));
    _failures++;
    _syncAllAfter(wait > _longestRetry ? _longestRetry : wait);
  }

  void _syncAllAfter(Duration wait) {
    if (_disposed) return;
    _retry?.cancel();
    _retry = Timer(wait, () => syncAll().ignore());
  }

  Future<T> _inTurn<T>(Future<T> Function() run) {
    final result = _tail.then((_) => run());
    _tail = result.then((_) {}, onError: (Object _) {});
    return result;
  }

  void _emit(DraftSyncEvent event) {
    if (!_disposed) _events.add(event);
  }

  void dispose() {
    _disposed = true;
    _retry?.cancel();
    for (final timer in _waiting.values) {
      timer.cancel();
    }
    _events.close().ignore();
  }
}
