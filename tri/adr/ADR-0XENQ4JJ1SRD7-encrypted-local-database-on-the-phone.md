# ADR-0XENQ4JJ1SRD7: Encrypted local database on the phone

- Status: Accepted (2026-12-28, by Zainab Alhommsi)
- Date: 2026-12-25

## Context

The app keeps diagnosis drafts, images that wait for their upload and cached lists on the phone, in
plain form. Since T-EF23M1VRJ69ZS unsent work stays there after a logout, so a shared phone holds
patient data for longer (NFR-05, NFR-06).

## Decision

1. **SQLite3 Multiple Ciphers in place of plain SQLite.** `sqlite3` 3.9.3, which drift already uses,
   has it as a build option (`hooks: user_defines: sqlite3: source: sqlite3mc` in `pubspec.yaml`).
   `sqlite3` becomes a direct dependency at the version already locked. No other package is added.
   Its build step downloads the library from the package's GitHub release and checks its SHA-256, as
   it does for plain SQLite today.
2. **The library's default cipher**, ChaCha20-Poly1305, with a random 256-bit key given as a raw key.
   The app refuses to open the database when the library in use has no cipher.
3. **One key for the phone**, not one for each user. The queue and the drafts already belong to their
   user (T-EF23M1VRJ69ZS). A key for each user would need the user's password at every start, also
   without a network. So the encryption protects against somebody who reads the phone's storage, not
   against another user of the app.
4. The key is made at the first start, kept in the platform's secure storage and never logged; an
   error of the statement that gives the key to SQLite goes on without that statement. On Android
   the key has its own storage namespace, with `resetOnError` and `migrateOnAlgorithmChange` off: by
   default the plugin deletes what it cannot read and says that there is nothing. The namespace has
   its own Keystore entry, so a reset of the storage of the session or the sensor cannot reach it.
5. **The waiting images are in the encrypted database**, in their own table (schema version 3), not
   in files. One key and one transaction cover both, and no other encryption library is needed. An
   image is at most 2 MB.
6. **An existing plain database is copied, the copy is encrypted and checked, and only then the plain
   one is deleted.** A phone switched off at any point starts again from a complete database. A plain
   database that is damaged cannot be moved: it is deleted, not set aside, because it would leave
   patient data on the phone in plain form. The app then starts empty and tells the user, as in 7.
7. **A lost key:** what it protected cannot be read by anybody. The encrypted file is set aside, the
   app starts with an empty database and tells the user once. When secure storage only fails to
   answer, nothing is changed, and the next start tries again.
8. The app's data is left out of Android backups and of transfers to a new phone.

## Alternatives

- **`sqlcipher_flutter_libs`:** at end of life.
- **SQLCipher through `sqlite3`:** adds OpenSSL on Android, for the same protection.
- **Encrypted image files:** need a second library for the encryption, and a file and its queue row
  can get out of step.
- **Nothing, trusting Android's own storage encryption:** it does not protect a phone that is
  unlocked or rooted, or a backup.

## Consequences

- SQLite3 Multiple Ciphers has the MIT licence. Its version follows the `sqlite3` package.
- The database file cannot be opened with an ordinary SQLite tool while debugging.
- When Android's Keystore loses its entry for good, the app cannot tell this from a storage that
  fails for now. It keeps the file and goes on saying that the local data is not available, until
  the app's data is cleared. This is preferred to deleting unsent work on a guess.
- The namespace and the algorithms of the key's storage cannot be changed without moving the key.
- The app cannot go back to a version without encryption: that one does not find the data.
- Deleting a file does not wipe flash storage: old plain data may stay in unused blocks until the
  phone writes over them.
- While an image is made smaller it is briefly a file in the app's cache.

## Reconsideration

A start that takes noticeably longer on a mid-range phone (NFR-01), or a `sqlite3` version without
this build option.
