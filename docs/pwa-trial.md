# PWA trial on an iPhone (T-3EAZ668WHB202)

**Result: not decided.** The desktop part passed on 2026-12-29, and so did a first run on an iPhone the same day (section 5). To be
confirmed by the person who ran it: the network (Syria, mobile data, no VPN), the iPhone model and the steps the server cannot see.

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
| iPhone model | |
| iOS version | |
| Network, and where | |
| Date, and who | |

| # | Step | Passed? | Time or note |
| --- | --- | --- | --- |
| 1 | Open the address for the first time, until the login shows | | |
| 2 | The text is Arabic, right to left, in the app's font | | |
| 3 | Close the tab and open it again, until the app shows | | |
| 4 | Share → Add to Home Screen; the icon has the SPU seal | | |
| 5 | Open it from the Home Screen: no address bar | | |
| 6 | Log in as `demo_supervisor` | | |
| 7 | العيادة اليوم → the triangle at the top (الإبلاغ عن عطل) → التقاط صورة: take a photo | | |
| 8 | The photo says it was uploaded | | |
| 9 | Airplane mode on, take another photo: it waits | | |
| 10 | Close the app completely, airplane mode off, open it again | | |
| 11 | Still logged in | | |
| 12 | The waiting photo is on the server: the log below shows 2 photos | | |
| 13 | Scrolling, typing Arabic and the keyboard feel normal | | |

For step 12, on the computer: `powershell -ExecutionPolicy Bypass -File deploy\pwa-trial\log.ps1`. It must say 2 photos.

## 4. Go or no-go

**Go** when steps 1 to 12 pass, the first load is bearable on a mobile network and the second takes a few seconds. **No-go**
when the login or a photo is lost, or the address does not open without a VPN. What a bearable time is: to be confirmed by
the clinic.

Decision: not made yet.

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

The tester (Hamza) says everything works. The computer with the server got its internet from the same phone's mobile data, so airplane
mode cut off the server too: the app met a dead connection and a dead server at once, and kept the photo.

To be confirmed: that the VPN was off and the phone was in Syria, the operator, the iPhone model, and how long the first opening took on
the phone.
