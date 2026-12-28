import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/connectivity/connectivity_provider.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/db/database_provider.dart';
import 'package:spu_dental/core/uploads/image_compressor.dart';
import 'package:spu_dental/core/uploads/image_temp_folders.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/core/uploads/uploads_providers.dart';

import '../api/fake_adapter.dart';
import '../api/test_tokens.dart';
import 'upload_fakes.dart';

class _Offline implements ConnectivitySource {
  @override
  Stream<ConnectivityStatus> watch() => const Stream.empty();
}

/// Starts the clean-up while the image is being compressed.
class _CleaningEncoder extends FakeEncoder {
  _CleaningEncoder(this.folders) : super(1024);

  final ImageTempFolders folders;

  @override
  Future<int> encode({
    required String source,
    required String target,
    required int maxSide,
    required int quality,
  }) async {
    await folders.deleteLeftovers();
    return super.encode(source: source, target: target, maxSide: maxSide, quality: quality);
  }
}

void main() {
  late Directory root;
  late ImageTempFolders folders;

  setUp(() {
    root = Directory.systemTemp.createTempSync('temp_folders_');
    folders = ImageTempFolders(root: root);
  });

  tearDown(() => root.deleteSync(recursive: true));

  /// The folder of an app that was killed while it compressed an image.
  Future<Directory> leftover() async {
    final folder = await ImageTempFolders(root: root, run: 'earlier').create();
    File('${folder.path}/source').writeAsBytesSync([1, 2, 3]);
    return folder;
  }

  Directory folderWith(String name, List<String> files) {
    final folder = Directory('${root.path}/$name')..createSync();
    for (final file in files) {
      File('${folder.path}/$file').writeAsBytesSync([1]);
    }
    return folder;
  }

  Future<UploadItem> enqueueBytes(AppDatabase db, ImageEncoder encoder, ImageTempFolders temp) =>
      UploadQueueRepository(
        database: db,
        userId: () async => 7,
        compressor: ImageCompressor(encoder: encoder),
        folders: temp,
      ).enqueueBytes(
        userId: 7,
        bytes: Uint8List.fromList([1, 2, 3]),
        kind: UploadKind.xray,
        patientId: 4,
        owner: const UploadOwner('step', 12),
      );

  test('a leftover of an earlier run is deleted', () async {
    final old = await leftover();
    await folders.deleteLeftovers();
    expect(old.existsSync(), isFalse);
  });

  test('a folder of this run stays, also for another instance', () async {
    final inUse = await folders.create();
    await folders.deleteLeftovers();
    await ImageTempFolders(root: root).deleteLeftovers();
    expect(inUse.existsSync(), isTrue);
  });

  test('an image added during the clean-up is queued, and leaves no folder', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final item = await enqueueBytes(db, _CleaningEncoder(folders), folders);
    expect(await imageIn(db, item.id), isNotNull);
    expect(root.listSync(), isEmpty);
  });

  test('a leftover of the version before is deleted', () async {
    final both = folderWith('image_aB3xY9', ['source', 'image.jpg']);
    final one = folderWith('image_Zz0000', ['image.jpg']);
    await folders.deleteLeftovers();
    expect(both.existsSync(), isFalse);
    expect(one.existsSync(), isFalse);
  });

  test('everything else in the temporary folder stays', () async {
    final others = <FileSystemEntity>[
      folderWith('0f8fad5b-d9cb-469f-a165-70867728950e', ['IMG_0001.jpg']),
      folderWith('image_picker_4F2A', ['image.jpg']),
      folderWith('image_aB3xY9', ['image.jpg', 'other.txt']),
      folderWith('image_cache1', ['photo.jpg']),
      folderWith('image_empty1', []),
      folderWith('my_spu_upload_earlier_1', ['source']),
      File('${root.path}/image_picker_1.jpg')..writeAsBytesSync([1]),
      File('${root.path}/spu_upload_file')..writeAsBytesSync([1]),
    ];
    await folders.deleteLeftovers();
    for (final other in others) {
      expect(other.existsSync(), isTrue, reason: other.path);
    }
  });

  test('a folder that cannot be deleted is skipped, and the others are deleted', () async {
    final stuck = await leftover();
    final old = await leftover();
    final failing = ImageTempFolders(
      root: root,
      delete: (folder) async {
        if (folder.path == stuck.path) {
          throw FileSystemException('in use', folder.path);
        }
        await folder.delete(recursive: true);
      },
    );
    await failing.deleteLeftovers();
    expect(stuck.existsSync(), isTrue);
    expect(old.existsSync(), isFalse);
  });

  test('a temporary folder that cannot be read is harmless', () async {
    await ImageTempFolders(root: Directory('${root.path}/missing')).deleteLeftovers();
  });

  test('an image is queued also when its folder cannot be deleted', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final failing = ImageTempFolders(
      root: root,
      delete: (folder) async => throw FileSystemException('in use', folder.path),
    );
    final item = await enqueueBytes(db, FakeEncoder(1024), failing);
    expect(await imageIn(db, item.id), isNotNull);
  });

  for (final fails in [false, true]) {
    test(
      'at start leftovers go and the queue is sent${fails ? ', also when a delete fails' : ''}',
      () async {
        final old = await leftover();
        final db = AppDatabase(NativeDatabase.memory());
        final adapter = FakeAdapter((_) async => const FakeResponse(201, {'id': 7}));
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            connectivitySourceProvider.overrideWithValue(_Offline()),
            tokenStoreProvider.overrideWithValue(InMemoryTokenStore(tokensOf(7))),
            imageCompressorProvider.overrideWithValue(ImageCompressor(encoder: FakeEncoder(1024))),
            imageTempFoldersProvider.overrideWithValue(
              fails
                  ? ImageTempFolders(
                      root: root,
                      delete: (folder) async => throw FileSystemException('in use', folder.path),
                    )
                  : folders,
            ),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
        });
        container.read(dioProvider).httpClientAdapter = adapter;
        const owner = UploadOwner('step', 1);
        final queue = container.read(uploadQueueProvider);
        await queue.enqueueBytes(
          userId: 7,
          bytes: Uint8List.fromList([1]),
          kind: UploadKind.photo,
          patientId: 4,
          owner: owner,
        );

        container.listen(uploadSenderProvider, (_, _) {});

        await queue
            .watchOwner(owner)
            .firstWhere((items) => items.single.isUploaded)
            .timeout(const Duration(seconds: 10));
        for (var i = 0; i < 100 && !fails && old.existsSync(); i++) {
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        expect(old.existsSync(), fails);
      },
    );
  }
}
