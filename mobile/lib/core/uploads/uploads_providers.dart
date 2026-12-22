import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../api/api_providers.dart';
import '../connectivity/connectivity_provider.dart';
import '../db/database_provider.dart';
import 'image_compressor.dart';
import 'media_picker.dart';
import 'upload_queue.dart';
import 'upload_sender.dart';
import 'upload_service.dart';
import 'uploads_work.dart';

final mediaPickerProvider = Provider<MediaPicker>((ref) => ImagePickerMediaPicker());

final imageCompressorProvider = Provider<ImageCompressor>(
  (ref) => const ImageCompressor(encoder: FlutterImageEncoder()),
);

/// The queue in the app's database; files go under the app support folder, never the
/// gallery.
final uploadQueueProvider = Provider<UploadQueueRepository>(
  (ref) => UploadQueueRepository(
    database: ref.watch(appDatabaseProvider),
    userId: ref.watch(loggedInUserProvider),
    compressor: ref.watch(imageCompressorProvider),
    storageDirectory: getApplicationSupportDirectory,
  ),
);

/// The sender: started when first listened to (SpuDentalApp, once logged in), and woken
/// at once each time the connection comes back.
final uploadSenderProvider = Provider<UploadSender>((ref) {
  final sender = UploadSender(
    database: ref.watch(appDatabaseProvider),
    api: ref.watch(apiClientProvider),
    userId: ref.watch(loggedInUserProvider),
  );
  ref.listen(connectivityStatusProvider, (_, next) {
    if (next.value == ConnectivityStatus.online) sender.wake(now: true).ignore();
  });
  ref.onDispose(sender.dispose);
  sender.start().ignore();
  return sender;
});

final uploadServiceProvider = Provider<UploadService>(
  (ref) => UploadService(
    picker: ref.watch(mediaPickerProvider),
    queue: ref.watch(uploadQueueProvider),
    sender: ref.watch(uploadSenderProvider),
  ),
);

/// The images on the phone, for the login and logout.
final uploadsWorkProvider = Provider<UploadsWork>(
  (ref) => UploadsWork(ref.watch(uploadQueueProvider), ref.watch(uploadSenderProvider)),
);

/// The uploads of one record, for "waiting to upload" and the media ids to submit. It ends
/// with the screen, so nothing of it is left for the next user.
final uploadsForOwnerProvider = StreamProvider.autoDispose.family<List<UploadItem>, UploadOwner>(
  (ref, owner) => ref.watch(uploadQueueProvider).watchOwner(owner),
);
