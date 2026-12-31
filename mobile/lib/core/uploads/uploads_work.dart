import '../db/tables.dart';
import '../local_work/local_work.dart';
import 'upload_queue.dart';
import 'upload_sender.dart';

/// The upload queue as [LocalWork]: images not submitted stay at logout and are sent when
/// their user logs in again.
class UploadsWork implements LocalWork {
  const UploadsWork(this._queue, this._sender);

  final UploadQueueRepository _queue;
  final UploadSender _sender;

  @override
  Future<bool> hasUnsent(int userId) => _queue.hasUnsent(userId);

  @override
  Future<List<KeptWork>> kept(int userId) async => [
    for (final upload in await _queue.kept(userId)) _kept(upload),
  ];

  @override
  Future<void> deleteFinished() => _queue.deleteReleased();

  @override
  Future<void> resume() => _sender.wake(now: true);

  KeptWork _kept(KeptUpload upload) {
    final item = upload.item;
    final owner = item.owner;
    final place = _placeOf(owner);
    return KeptWork(
      key: 'upload.${item.id}',
      kind: item.kind == UploadKind.xray ? KeptKind.xray : KeptKind.photo,
      place: place,
      since: upload.pickedAt,
      state: item.state,
      canFinish: place != KeptPlace.other && !_isOfClosedForm(owner!),
      ticketId: place == KeptPlace.repair && !_isOfClosedForm(owner!) ? owner.id : null,
      delete: () => _queue.drop(item.id),
      // Whose it is is not known, so nobody is shown the picture.
      preview: upload.hasUser ? () => _queue.imageOf(item.id) : null,
      claim: upload.hasUser ? null : () => _claim(item.id),
    );
  }

  Future<void> _claim(int id) async {
    await _queue.claim(id);
    _sender.wake().ignore();
  }

  static KeptPlace _placeOf(UploadOwner? owner) => switch (owner?.kind) {
    'step' => KeptPlace.caseStep,
    'diagnosis' => KeptPlace.diagnosis,
    'maintenance_round' => KeptPlace.round,
    'maintenance_repair' => KeptPlace.repair,
    'fault_report' => KeptPlace.faultReport,
    _ => KeptPlace.other,
  };

  /// Before P2.2h the photos of a round, a repair and a fault report belonged to the time their
  /// form was opened, in milliseconds, and no form ever asks for them again. No id of a record
  /// is that large.
  static bool _isOfClosedForm(UploadOwner owner) => owner.id > 1000000000000;
}
