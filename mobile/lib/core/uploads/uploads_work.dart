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
  Future<void> deleteFinished() => _queue.deleteReleased();

  @override
  Future<void> resume() => _sender.wake(now: true);
}
