# nanopix_bridge_client

The phone's side of Nanopix Bridge, the program on a clinic's PC that lists the X-ray sensor
images (ST-16, SV-16, BR-16; SRS section 9). Copied from the Nanopix Bridge project and reduced to
what DentERP uses; why and what was left out: ADR-C5SVB6GZV3TAM in `tri/adr/`.

| File in `lib/src/` | Role |
| --- | --- |
| `bridge_client.dart` | Pairing, WebSocket with reconnect and heartbeat, downloads, `clear()` |
| `wait_list.dart` | The clinic's image list, newest first; removing a wrong row |
| `bridge_discovery.dart` | Finds the bridge of a clinic number by UDP broadcast |
| `bridge_store.dart` | The storage the app implements, and an in-memory one for tests |
| `bridge_credentials.dart` | Address, clinic number and session token |
| `bridge_exception.dart` | The error codes; the package throws nothing else |

Rules: it writes nothing to disk, logs nothing, and puts no pairing code, token or patient name in
an exception or a `toString`.

## Tests

They use a fake bridge on this computer (`test/fake_bridge.dart`), never a real one. Run them from
`mobile/`, so that they use the app's `pubspec.lock`:

```bash
flutter test packages/nanopix_bridge_client/test
```

`flutter analyze` in `mobile/` covers the package too, with the app's rules.
