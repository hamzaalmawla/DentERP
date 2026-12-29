# PWA trial on an iPhone (T-3EAZ668WHB202)

**Result: not decided.** The desktop part passed on 2026-12-29. The run on a real iPhone in Syria has not happened yet.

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

1. The trial needs an HTTPS address that opens in Syria without a VPN. A plain `http://` address does not work: the browser
   then refuses the login's storage. Any server with Docker will do; TLS ends in front of
   port 8022, and what ends it must send `X-Forwarded-Proto: https`.
2. Build the app (Flutter 3.50.2), in `mobile/`:

   ```
   dart run tool/merge_arb.dart
   flutter build web --release --no-web-resources-cdn --base-href /app/ --dart-define=API_BASE_URL=/api/v1/
   ```

   In Git Bash on Windows set `MSYS_NO_PATHCONV=1` first, or run it in PowerShell.
3. Copy `deploy/.env.example` to `deploy/.env`. Give every password, key and secret in it a new value, because the address is
   public. Then set, with the real host name:
   - `DJANGO_SETTINGS_MODULE=config.settings.staging` (the default one shows errors with their details to everybody) and
     a `JWT_SIGNING_KEY` of its own
   - `DJANGO_ALLOWED_HOSTS=<host>,web,localhost`
   - `DJANGO_CSRF_TRUSTED_ORIGINS=https://<host>`
   - `S3_PUBLIC_ENDPOINT_URL=https://<host>`
4. Start it and load the demo data:

   ```
   docker compose -f deploy/docker-compose.yml -f deploy/pwa-trial/docker-compose.yml up -d --wait web worker pwa
   docker compose -f deploy/docker-compose.yml -f deploy/pwa-trial/docker-compose.yml exec web python manage.py seed_demo
   ```

   The demo password is in the public README. Never enter a real patient, and stop the trial when it is over.
5. The app is at `https://<host>/app/`.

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
| 12 | The waiting photo is on the server: the log below has a second `POST /api/v1/media/` with 201 | | |
| 13 | Scrolling, typing Arabic and the keyboard feel normal | | |

For step 12, on the server: `docker compose -f deploy/docker-compose.yml -f deploy/pwa-trial/docker-compose.yml logs pwa`.

## 4. Go or no-go

**Go** when steps 1 to 12 pass, the first load is bearable on a mobile network and the second takes a few seconds. **No-go**
when the login or a photo is lost, or the address does not open without a VPN. What a bearable time is: to be confirmed by
the clinic.

Decision: not made yet.
