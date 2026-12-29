# ADR-7ZADWZVWJH4CF: Login and patient data in the browser

- Status: Proposed (for review by Zainab Alhommsi before anything is built)
- Date: 2026-12-29
- Task: T-D71A9AC81HQ76

## Context

The iPhone gets the app as a web app (docs/decisions.md, 2026-12-25; still to be agreed by the client). On Android the login and
the database key are in the Keystore and the database is encrypted (ADR-0XENQ4JJ1SRD7). In the browser build of today:

- **The login is hardly protected.** `flutter_secure_storage` encrypts the tokens, but keeps its key in the same `localStorage`,
  next to them. Whoever reads the storage has both. The refresh token lasts 30 days.
- **The database is plain:** diagnosis drafts and waiting photos.
- **The browser may keep API answers on disk.** Only a few endpoints send `Cache-Control: no-store`.
- **Safari may delete the storage.** In a Safari tab, after seven days of Safari use without a visit. An app on the Home Screen has
  its own count, and WebKit does not expect to delete its data; a full phone still can. The two do not share their storage.

What helps: a browser can make a key that no script can read out (a non-extractable `CryptoKey`) and keep it in IndexedDB. WebKit
encrypts such a stored key with a master key from the iPhone's Keychain (`SerializedCryptoKeyWrapCocoa.mm`).

**Protected against:** somebody who reads the phone's storage or a copy of it; the next user of a shared phone; a stolen login that
is used elsewhere. **Not against:** somebody with the unlocked phone while a user is logged in, or a script that runs inside our own
page. Such a script can use the key, but cannot take it away.

## Decision

1. **One non-extractable AES-GCM key of 256 bits for the browser**, made at the first start and kept in IndexedDB. It is never
   exported, logged or sent. Every value gets a new random IV and is bound to where it belongs (table, row and user), so a value
   that is moved to another row does not open.
2. **The tokens and the roles** are encrypted with it, in place of `flutter_secure_storage`, in the browser only. The login API does
   not change.
3. **Patient data in the browser is only unsent work**, as on Android: diagnosis drafts and images that wait. Their content
   (`diagnosis_drafts.payload`, `upload_images.bytes`) is encrypted before it goes to the database. Server ids, states and times
   stay readable: without the server they name nobody. Lookups stay plain, they hold no patient. Everything else, such as patient
   records, lists and sensor images, stays in memory only.
4. **Nothing falls back to plain.** Without the key or its storage the app keeps nothing and says so.
5. **Every API answer says `Cache-Control: no-store`**, unless the endpoint sets something else for data without patients. The app
   has no service worker that keeps API answers or photos.
6. **Logout and shared phones: the rules of Android** (docs/decisions.md, 2026-12-22). Logout deletes the tokens, the roles and the
   work nobody needs any more. Unsent work stays, encrypted, for the user who made it; the app warns first. Another user never sees
   it. One key serves the browser, so between users the app separates them, not the encryption.
7. **On an iPhone, login is only in the app opened from the Home Screen.** In a Safari tab the page shows how to add it
   (T-56ZAJAV1SY9N4 writes that guide). Work left in a tab would be deleted after a week, and the app on the Home Screen would not
   find it. The app asks for persistent storage after the login.
8. **When the storage was cleared, the app opens on the login.** It cannot know what was lost, because the sign that something was
   there is deleted too. So a login on empty storage says once: "There is no unsent work on this phone. What was not sent before must
   be entered again." When only the key is gone, what it protected is deleted and the app says that it is lost.
9. **`/app/` gets a strict `Content-Security-Policy`:** scripts, connections and workers only from our own address, no inline script,
   no framing. It is built in T-BWF811EGP9SXY and is needed before users get the app, because points 1 and 2 count on no foreign
   script running.

## Alternatives

- **SQLite with encryption in the browser** (`sqlite3mc.wasm`, the same library as on Android). It would also hide the ids. But the
  package calls it experimental; drift's ready worker cannot take a key, so we would build and maintain our own; and SQLite needs
  the key as text, so a script could read it out.
- **The refresh token in an `HttpOnly` cookie.** Better against a foreign script: it could not even use the token itself. It needs
  another login, refresh and logout for the web, protection against forged requests, and another way to know the user offline. Left
  out for now because of points 1 and 9. See the questions below.
- **A key that the server gives at login.** After a logout nobody could read the data. But the app could not open a draft without a
  network, which NFR-10 asks for and the trial showed to matter.
- **Keeping no patient data.** Safest, but a photo or a draft made without a network would be lost.
- **Deleting unsent work at logout.** Loses work, and differs from Android.

## Consequences

- No new package: the browser has the encryption. The code is a port with two adapters, chosen when the app is compiled. On Android
  it changes nothing, because the whole database is encrypted there.
- The inline script and styles in `web/index.html` must move to files, or be allowed by their hash.
- The browser build of today has no users. Its data is deleted at the first start of the new version, not moved.
- Reading the tokens takes a few steps, so nothing that needs the tap itself may wait for it (found in the trial).
- What the task builds: points 1 to 4, 6 and 8. Point 5 is a small backend change and point 7 belongs with T-56ZAJAV1SY9N4; both
  need their place in a task before the build starts.
- To be tried on a real iPhone before the task is closed: the key survives closing the app, restarting the phone and a week without
  use.

## Questions for the review

1. Is point 7 acceptable: no login in a Safari tab on an iPhone?
2. Is the refresh token without an `HttpOnly` cookie acceptable for Release 1? If not, the change of the login API becomes its own
   task before T-D71A9AC81HQ76.
3. Is it acceptable that server ids and times stay readable?

## Reconsideration

A foreign script found running in the app, a new version of WebKit that no longer protects stored keys, or `sqlite3` calling its
encryption for browsers stable.

## Sources

- [WebKit: Updates to Storage Policy](https://webkit.org/blog/14403/updates-to-storage-policy/)
- [WebKit: seven-day cap and Home Screen apps](https://webkit.org/blog/10218/full-third-party-cookie-blocking-and-more/)
- [WebKit source: how stored keys are wrapped](https://github.com/WebKit/WebKit/blob/main/Source/WebCore/crypto/cocoa/SerializedCryptoKeyWrapCocoa.mm)
- `flutter_secure_storage_web` 2.1.1, `drift` 2.36.0 and `sqlite3` 3.9.3: the source in the locked packages
