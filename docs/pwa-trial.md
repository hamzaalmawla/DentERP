# PWA trial on an iPhone (T-3EAZ668WHB202)

**Result: go.** On 2026-12-29 the app passed on a computer and then on an iPhone 13 in Syria, on mobile data without a VPN. The
answer is about the technique only: the client has not agreed yet (T-EKPN8XCCD7GJ4), and the data in the browser is not encrypted.

The trial is on the branch `t-3eaz668whb202-pwa-trial`, which is never merged. It holds demo data only: the browser's
database is **not encrypted** in it.

## 1. What was tried on the computer (2026-12-29)

Google Chrome at the size of an iPhone, the release build at `/app/`, the API with the data of `seed_demo`.

| Step | Result |
| --- | --- |
| The app builds for the browser from the Android code | Passed |
| Login screen in Arabic, right to left, with the app's own font | Passed |
| Log in as a supervisor; approvals and clinic today show live data | Passed |
| A 4.4 MB photo while the upload is blocked | "Waiting to upload" |
| The app is reloaded, then the upload is allowed | Still logged in; sent once, same idempotency key, upright |
| Requests to another server while the app loads | None |
| First load, 4 Mbit/s and 150 ms delay | 11.4 s, 4.7 MB |
| Second load, same connection | 1.5 s |

Safari takes another file of the engine (`canvaskit.wasm`, 2.9 MB instead of 2.1 MB compressed), so its first load is about
0.9 MB larger. In the browser pane of the Claude app the local database did not open; in Chrome it did. Chrome says little about
Safari: storage, camera and memory have to be seen on the iPhone.

## 2. Prepare it (a person)

On a computer with Docker, in the folder of this branch. Demo data only; the start makes a new password and new secrets.

1. Build the app, only when `mobile/build/web` is missing or old (Flutter 3.50.2, PowerShell, in `mobile/`):
   `dart run tool/merge_arb.dart`, `flutter gen-l10n`, `dart run build_runner build`, then
   `flutter build web --release --no-web-resources-cdn --base-href /app/ --dart-define=API_BASE_URL=/api/v1/`.
2. Start: `powershell -ExecutionPolicy Bypass -File deploy\pwa-trial\start.ps1`. It opens a public HTTPS address through a
   Cloudflare quick tunnel (no account, nothing to install), and shows the address, the user and the password.
3. Keep the computer on and awake. **Do not stop and start in the middle**: a new start has a new address, and the iPhone keeps
   its login and photos per address.
4. End: `powershell -ExecutionPolicy Bypass -File deploy\pwa-trial\stop.ps1`. It closes the address and deletes the demo data.

If the address does not open in Syria without a VPN, try another network first. If it still does not, that is about Cloudflare
and not about the app: the trial then needs a server that opens there. The scripts were tried on 2026-12-29 without the public
address (`start.ps1 -Local`), then with it for the run in section 5.

## 3. On the iPhone

iOS 16.4 or later, on a Syrian mobile network, **without a VPN**. Use Safari.

| | |
| --- | --- |
| iPhone model | iPhone 13 |
| iOS version | 27.2.1 (Safari 27.2), from the server's log |
| Network, and where | Mobile data in Syria, no VPN; the operator was not noted |
| Date, and who | 2026-12-29, Hamza |

| # | Step | Passed? | Time or note |
| --- | --- | --- | --- |
| 1 | Open the address for the first time, until the login shows | Yes | About 10 s in the server's log; not measured on the phone |
| 2 | The text is Arabic, right to left, in the app's font | Yes | |
| 3 | Close the tab and open it again, until the app shows | Yes | Nothing large is downloaded again; not measured on the phone |
| 4 | Share → Add to Home Screen; the icon has the SPU seal | Yes | |
| 5 | Open it from the Home Screen: no address bar | Yes | |
| 6 | Log in as `demo_supervisor` | Yes | |
| 7 | العيادة اليوم → the triangle at the top (الإبلاغ عن عطل) → التقاط صورة: take a photo | Yes | Did nothing at first; passed after the fix (section 5) |
| 8 | The photo says it was uploaded | Yes | |
| 9 | Airplane mode on, take another photo: it waits | Yes | "Waiting to upload" |
| 10 | Close the app completely, airplane mode off, open it again | Yes | |
| 11 | Still logged in | Yes | |
| 12 | The waiting photo is on the server: the log below shows 2 photos | Yes | Uploaded by itself 5 s after opening |
| 13 | Scrolling, typing Arabic and the keyboard feel normal | Yes | Normal; it should become faster in general |

For step 12, on the computer: `powershell -ExecutionPolicy Bypass -File deploy\pwa-trial\log.ps1`. It must say 2 photos.

## 4. Go or no-go

**Go** when steps 1 to 12 pass, the first load is bearable on a mobile network and the second takes a few seconds. **No-go**
when the login or a photo is lost, or the address does not open without a VPN. What a bearable time is: to be confirmed by
the clinic.

Decision: **go**, 2026-12-29. Every step passed. The tester found the speed good enough to go on, and wants it better later.

## 5. First run on an iPhone (2026-12-29)

From the server's log and what the tester said. Safari 27.2, iOS 27.2.1, through a Cloudflare quick tunnel. Times are UTC.

| Seen | Result |
| --- | --- |
| The address opens and the login works | Passed |
| First opening, until the engine was downloaded | About 10 s (11:54:00); the time on the phone was not measured |
| Opening again | Nothing large is downloaded again (304) |
| Camera and gallery buttons | **Did nothing.** The login was decrypted before the picker opened, and Safari then ignores it. Fixed the same day (T-45R33J6D30Y0T) |
| Photos after the fix | Two uploaded, 12:06:08 and 12:06:41 |
| The app is opened again | Still logged in, 12:07:21 |
| A photo in airplane mode | The app said it was waiting to upload (seen by the tester). After the app was opened again a third photo uploaded by itself, 12:07:24 |

The computer with the server got its internet from the same phone's mobile data, so airplane
mode cut off the server too: the app met a dead connection and a dead server at once, and kept the photo.

## 6. A faster first opening (T-5N8P9S5EEV9PP, 2026-12-31)

Measured on one computer, old and new in turn, three times each: the production build in Google Chrome at the size of an iPhone 13,
4 Mbit/s and 150 ms, with the larger engine file that Safari takes (`mobile/tool/web_speed.mjs`). The middle value until the login
shows; the time on an iPhone is not measured yet.

| | Before | After |
| --- | --- | --- |
| First opening | 11.6 s, 5.36 MB | 9.1 s, 4.08 MB |
| First opening after a new release | 11.6 s, 5.36 MB | 4.2 s, 1.11 MB |
| Next opening | About 2 s, nothing large | About 2 s, nothing large |

What the first opening downloads, in KB (the totals above are without `drift_worker.js`, which Chrome does not count):

| File | Before | After |
| --- | --- | --- |
| The engine (`canvaskit.wasm`, `.js`) | 2,985 | 2,295 |
| The app (`main.dart.js`) | 1,479 | 1,112 |
| The database (`sqlite3.wasm`, `drift_worker.js`), after the login shows | 474 | 409 |
| Fonts | 321 | 258 |
| The seal on the login | 157 | 41 |

**What changed.** Brotli instead of gzip; the time of a file on the server comes from its content, so a release makes the phone load
only what changed; the seal is a WebP image. "Before" counts a new time on every file at each release, as the build on GitHub gives.

**What was tried and left out**

- **Asking for the app and the fonts earlier (`preload`).** Chrome gained a round trip. In WebKit, Safari's engine (the test build of
  Playwright), the fonts were loaded twice and at the second opening the engine and the app again: up to 3.5 MB more.
- **Flutter's WebAssembly build.** 0.23 MB (7%) less to download, with another engine that has to be tried on an iPhone first.
- **Splitting the app by role.** The app's own code is a sixth of `main.dart.js`; the rest is needed for the login too.

**The screens.** Scrolled in the same Chrome with the demo data of `seed_demo`: at the computer's own speed no frame of the two
heaviest screens took longer than 33 ms. With the processor slowed four times "clinic today" (about half of its frames) and the
supervisor's notifications (a quarter) were slow, and the other nine screens 14% or less. The time goes into building the rows
that come into view; no single cause was found, so nothing was changed. **Which screens feel slow on the iPhone: to be confirmed
by Hamza.**

### On the iPhone (a person)

The same iPhone, the same place and network, no VPN, old and new one after the other. Needs a server with each version: the
staging server, first with the image before this task and then with the one after it.

1. Settings → Apps → Safari → Clear History and Website Data. It also logs out of other websites in Safari.
2. Start the stopwatch of another phone and open `https://<address>/app/`. Stop when the login shows: the **first opening**.
3. Close Safari completely and open the address again: the **next opening**.
4. Steps 1 to 3 three times, then the same with the new version. Write the middle values here.

| iPhone, iOS, network, date, who | First, before | First, after | Next, before | Next, after |
| --- | --- | --- | --- | --- |
| | | | | |
