import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_providers.dart';
import '../connectivity/connectivity_provider.dart';
import '../db/database_provider.dart';
import 'image_compressor.dart';
import 'image_temp_folders.dart' if (dart.library.js_interop) 'image_temp_folders_browser.dart';
import 'media_picker.dart';
import 'upload_queue.dart';
import 'upload_sender.dart';
import 'upload_service.dart';
import 'uploads_work.dart';

final mediaPickerProvider = Provider<MediaPicker>((ref) => ImagePickerMediaPicker());

final imageCompressorProvider = Provider<ImageCompressor>(
  (ref) => const ImageCompressor(encoder: FlutterImageEncoder()),
);

/// Where an image is a readable file while it is compressed.
final imageTempFoldersProvider = Provider<ImageTempFolders>((ref) => ImageTempFolders());

/// The queue in the app's database, with the images.
final uploadQueueProvider = Provider<UploadQueueRepository>(
  (ref) => UploadQueueRepository(
    database: ref.watch(appDatabaseProvider),
    userId: ref.watch(loggedInUserProvider),
    compressor: ref.watch(imageCompressorProvider),
    folders: ref.watch(imageTempFoldersProvider),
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
  // An app killed while it compressed an image left it readable on the phone.
  ref.watch(imageTempFoldersProvider).deleteLeftovers().ignore();
  sender.start().ignore();
  return sender;
});

final uploadServiceProvider = Provider<UploadService>(
  (ref) => UploadService(
    picker: ref.watch(mediaPickerProvider),
    queue: ref.watch(uploadQueueProvider),
    sender: ref.watch(uploadSenderProvider),
    onNotKept: () => ref.read(localDataProblemProvider.notifier).report(LocalDataProblem.full),
    openPickerFirst: kIsWeb,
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
