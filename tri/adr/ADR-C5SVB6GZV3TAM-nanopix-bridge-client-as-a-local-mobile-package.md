# ADR-C5SVB6GZV3TAM: Nanopix Bridge client as a local mobile package

- Status: Superseded on 2026-12-27 by docs/decisions.md, "The app reads sensor images from the server
  only" (T-FKR55E3HHGGKE); the package is removed. Accepted by Zainab on 2026-12-22, not reviewed by
  the other developer
- Date: 2026-12-22

## Context

The sensor image list (ST-16, SV-16, BR-16, US-27) needs the app to talk to Nanopix Bridge, the
separate program on each clinic's PC (docs/decisions.md, 2026-12-07). The design reuses the client
part of the Nanopix Bridge Flutter package: `BridgeClient`, `WaitList` and discovery. That package
is not published and has no repository the app or CI could fetch, and it was written as a
general app: it keeps the session token, the list with patients' names and the images unencrypted
in Hive, opens screens by itself, and prints to the log.

The DentERP repository is public. Zainab agreed on 2026-12-22 to publish the client part, and only
it.

## Decision

1. The client part is copied into `mobile/packages/nanopix_bridge_client/`, a path dependency of
   the app. DentERP owns this copy; it is not kept in step with the original automatically. The
   bridge's protocol is the contract between the two (bridge 1.1 or later, which sends its clinic
   number).
2. **The package writes nothing to disk.** It asks for a `BridgeStore`, which the app implements in
   P2.10: the session token in secure storage, the list and previews where `clear()` can delete
   them completely. An in-memory implementation serves the tests.
3. **One `clear()` ends everything** (BR-16): connection, list, token and previews. What was under
   way when it is called can neither be shown nor saved afterwards. The client also calls it itself
   when the bridge refuses the token or when the PC turns out to belong to another clinic.
4. **Secrets and names stay out of texts.** The package logs nothing and throws only
   `BridgeException` with a code, never the underlying error (Dio's holds the request with the
   token, a JSON error quotes the text it could not read). The app maps the codes to localized
   messages. The pairing code is an argument that is not kept.
5. The bridge is found and checked by clinic number, not by clinic name. Rows of other clinics are
   dropped on arrival.
6. **Dependencies**, pinned to the versions already in `mobile/pubspec.lock`, so none moves:
   `web_socket_channel` 3.0.3 (until now only transitive) for the live list, and the app's `dio`
   5.11.1 instead of the original's `http`. The client makes its own `Dio`, because the app's one
   adds the DentERP token to every request.
7. CI analyzes the package with the app's strict rules and runs its tests with the app's lock file.

**Left out:** the bridge program and the example app; Hive; the history of exports with its
payload class (the list already carries each image's paths); cloud download and push
(`remote_push.dart`); opening screens (`export_router.dart`); pairing from a link; the bridge's
patient actions (call in, done, rename, reorder, add), which the design does not use. Removing a
wrong image stays.

## Accepted limit: plain HTTP on the clinic Wi-Fi

Already accepted for Release 1 (docs/decisions.md, 2026-12-07, point 5). The bridge has no TLS and
no user accounts, so the pairing code, the token and the images cross the clinic Wi-Fi unencrypted.
Discovery is not authenticated either: a device on that Wi-Fi that answers with a clinic's number
would be sent that clinic's code. The Wi-Fi password is the protection; a leaked code is renewed on
the PC.

## What the phones need (done in P2.10, not here)

- **Android:** the `INTERNET` permission in the main manifest. The app targets API 36 today. When
  it targets API 37, reaching the PC also needs the runtime permission `ACCESS_LOCAL_NETWORK`
  ([Android](https://developer.android.com/privacy-and-security/local-network-permission)).
  Flutter does not apply the platform's cleartext policy to Dart's own sockets
  ([Flutter](https://docs.flutter.dev/release/breaking-changes/network-policy-ios-android)), so
  `http://` and `ws://` may work without a manifest change. If a real phone shows otherwise, allow
  cleartext in a `network_security_config` rather than with `usesCleartextTraffic` for everything.
  `CHANGE_WIFI_MULTICAST_STATE` is only needed for mDNS; the broadcast is answered directly.
- **iOS:** `NSLocalNetworkUsageDescription`, in Arabic and English; iOS then asks the user.
  Sending the UDP broadcast needs Apple's multicast entitlement, which Apple grants on request.
  Without it the bridge must be found by mDNS (`NSBonjourServices`:
  `_nanopix-bridge._tcp`), which this client does not do: it needs another package and its own ADR.
  iOS builds have not started.

None of this has been tried on a phone.

## Alternatives

- **A Git dependency on the original.** It has no repository, and its Hive cache and unused parts
  would come along.
- **Code in `mobile/lib/`.** Possible, but a package keeps the bridge protocol apart from the app,
  with a small public surface and tests that need no app.
- **Keep `http`.** It is in the lock file already, but it would be a second HTTP client for three
  requests.
- **Encrypt the Hive cache.** Another storage engine next to drift and secure storage, for data the
  app must be able to delete at once.

## Consequences

- P2.10 writes the `BridgeStore`, the `SensorRepository`, the screens and the platform settings.
- A change of the bridge's protocol must be made here by hand.
- The bridge groups images by patient name and can only remove a whole row, so "remove a wrong
  image" (SV-16) removes every image of that row.
- Images opened in full are not kept by the client; the upload queue keeps the attached one.

## Reconsideration

Reopen when the bridge gets TLS or checks DentERP tokens (the "later" of the 2026-12-07 decision),
when an iOS build starts, or when a second app needs the client.
