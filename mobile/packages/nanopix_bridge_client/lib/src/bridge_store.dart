import 'dart:typed_data';

import 'bridge_credentials.dart';

/// Where the app keeps what [BridgeClient] must remember. The package itself writes nothing to
/// disk; the app implements this interface.
///
/// - The credentials hold the session token: keep them in secure storage.
/// - The list holds patients' names and the previews are their X-rays: keep them where [clear]
///   can delete them completely.
///
/// The client makes one write at a time and waits for it, so [clear] is never overtaken by an
/// older write.
abstract interface class BridgeStore {
  Future<BridgeCredentials?> readCredentials();
  Future<void> writeCredentials(BridgeCredentials credentials);

  /// The last list as JSON, shown before the phone has connected again.
  Future<String?> readList();
  Future<void> writeList(String json);

  /// A JPEG preview, by `WaitImage.exportId` (letters, digits, `-` and `_` only).
  Future<Uint8List?> readPreview(String exportId);
  Future<void> writePreview(String exportId, Uint8List bytes);

  /// Deletes every preview except those of [exportIds], the images still on the list.
  Future<void> keepOnlyPreviews(Set<String> exportIds);

  /// Deletes everything: credentials, list and previews.
  Future<void> clear();
}

/// Keeps everything in memory, for tests.
class InMemoryBridgeStore implements BridgeStore {
  BridgeCredentials? credentials;
  String? list;
  final Map<String, Uint8List> previews = {};

  bool get isEmpty => credentials == null && list == null && previews.isEmpty;

  @override
  Future<BridgeCredentials?> readCredentials() async => credentials;

  @override
  Future<void> writeCredentials(BridgeCredentials credentials) async =>
      this.credentials = credentials;

  @override
  Future<String?> readList() async => list;

  @override
  Future<void> writeList(String json) async => list = json;

  @override
  Future<Uint8List?> readPreview(String exportId) async => previews[exportId];

  @override
  Future<void> writePreview(String exportId, Uint8List bytes) async =>
      previews[exportId] = bytes;

  @override
  Future<void> keepOnlyPreviews(Set<String> exportIds) async =>
      previews.removeWhere((id, _) => !exportIds.contains(id));

  @override
  Future<void> clear() async {
    credentials = null;
    list = null;
    previews.clear();
  }
}
