/// Client of Nanopix Bridge, the program on a clinic's PC that lists the X-ray sensor images.
///
/// ```dart
/// final client = BridgeClient(store: store);          // the app's BridgeStore
/// if (!await client.start(sensorNumber)) {            // no session kept for this clinic
///   final bridge = await client.find(sensorNumber);   // null: not on this Wi-Fi
///   if (bridge != null) await client.pair(bridge, pairingCode: code);
/// }
/// client.waitList.entries;                            // newest first
/// await client.clear();                               // the chair was freed
/// ```
library;

export 'src/bridge_client.dart';
export 'src/bridge_credentials.dart';
export 'src/bridge_discovery.dart';
export 'src/bridge_exception.dart';
export 'src/bridge_store.dart';
export 'src/wait_list.dart';
