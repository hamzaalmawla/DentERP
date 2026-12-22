import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/connectivity/connectivity_provider.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/core/db/database_provider.dart';
import 'package:spu_dental/core/uploads/upload_queue.dart';
import 'package:spu_dental/core/uploads/uploads_providers.dart';

import '../api/fake_adapter.dart';
import '../api/test_tokens.dart';

class _FakeConnectivity implements ConnectivitySource {
  _FakeConnectivity(this.statuses);

  final Stream<ConnectivityStatus> statuses;

  @override
  Stream<ConnectivityStatus> watch() => statuses;
}

void main() {
  test(
    'the sender starts when first listened to and wakes when the connection comes back',
    () async {
      final temp = Directory.systemTemp.createTempSync('providers_');
      addTearDown(() => temp.deleteSync(recursive: true));
      final db = AppDatabase(NativeDatabase.memory());
      final statuses = StreamController<ConnectivityStatus>.broadcast();
      final connectivity = _FakeConnectivity(statuses.stream);
      var online = false;
      final adapter = FakeAdapter((options) async {
        if (!online) return const FakeResponse(503);
        return const FakeResponse(201, {'id': 7});
      });
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          connectivitySourceProvider.overrideWithValue(connectivity),
          tokenStoreProvider.overrideWithValue(
            InMemoryTokenStore(tokensOf(7)),
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
        await statuses.close();
      });
      container.read(dioProvider).httpClientAdapter = adapter;
      const owner = UploadOwner('step', 1);
      final pending = File('${temp.path}/p.jpg')..writeAsBytesSync([1, 2, 3]);
      await db
          .into(db.uploadQueue)
          .insert(
            UploadQueueCompanion.insert(
              userId: const Value(7),
              localPath: pending.path,
              kind: UploadKind.photo,
              patientId: 4,
              owner: owner.key,
              idempotencyKey: 'k',
              createdAt: DateTime.now(),
            ),
          );
      final items = container.listen(uploadsForOwnerProvider(owner), (_, _) {});
      addTearDown(items.close);

      // Listened to, as SpuDentalApp does once a user is logged in.
      final sender = container.listen(uploadSenderProvider, (_, _) {});
      addTearDown(sender.close);
      // Sent once at start; the server was down, so it waits for its back-off.
      final queue = container.read(uploadQueueProvider);
      await queue
          .watchOwner(owner)
          .firstWhere(
            (list) => list.single.state == UploadState.pending && list.single.attempts == 1,
          )
          .timeout(const Duration(seconds: 10));
      expect(adapter.to('media/'), hasLength(1));

      // Back online: the back-off is skipped and the item goes now.
      online = true;
      statuses.add(ConnectivityStatus.online);
      final uploaded = await queue
          .watchOwner(owner)
          .firstWhere((list) => list.single.isUploaded)
          .timeout(const Duration(seconds: 10));
      expect(uploaded.single.mediaId, 7);
    },
  );
}
