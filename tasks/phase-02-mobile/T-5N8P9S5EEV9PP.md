# T-5N8P9S5EEV9PP: P2.11i Faster first opening and smoother screens of the iPhone web app

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

N/A

## Build prompt

N/A

## Priority

P2

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

NFR-01

## Objective

The iPhone web app opens faster the first time and its screens feel smoother, measured before and after on the same phone and network.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [The trial](../../docs/pwa-trial.md): the first opening takes about 10 s; the tester (Hamza, 2026-12-29) found the app usable and wants it faster in general, not now
- [ADR-7ZADWZVWJH4CF](../../tri/adr/ADR-7ZADWZVWJH4CF-login-and-patient-data-in-the-browser.md): the strict Content-Security-Policy
- [deploy/README.md](../../deploy/README.md), "The web app"; [mobile/README.md](../../mobile/README.md), "Web"

## In scope

- A repeatable measurement of the first and the next opening on a computer: Chrome at iPhone size, 4 Mbit/s and 150 ms, with the engine file Safari takes
- The size of what is downloaded, how it is compressed, what the phone keeps after a new release, and the order in which the files are asked for
- The screens, measured in the same browser with demo data. Which screens feel slow on the phone: To be confirmed by Hamza
- Short steps for a person to measure on an iPhone

## Out of scope

- Android, unless the same change helps it
- `mobile/lib/core/uploads/`, `mobile/lib/features/maintenance/`, `mobile/lib/features/supervisor/report_fault/`: T-305SZFVHV3Q8S works there
- Another engine (Flutter's WebAssembly build): it needs its own trial on an iPhone

## Dependencies

- T-6ET3TQT13SQ77
- T-EKPN8XCCD7GJ4

## Blocking decisions

N/A

## Applicable ADRs

- [ADR-7ZADWZVWJH4CF](../../tri/adr/ADR-7ZADWZVWJH4CF-login-and-patient-data-in-the-browser.md), point 9

## Expected files

- `mobile/web/`
- `mobile/tool/web_speed.mjs`
- `mobile/assets/images/`, `mobile/pubspec.yaml` (assets only, no package)
- `mobile/lib/features/auth/login/view/login_view.dart`
- `mobile/test/core/web/`
- `backend/Dockerfile`, `backend/pack_web_app.sh`
- `deploy/nginx/templates/default.conf.template`
- `.github/workflows/deploy-staging.yml`
- `mobile/README.md`, `deploy/README.md`, `docs/pwa-trial.md`, `docs/decisions.md`

## Implementation steps

1. The measurement, and the numbers before any change
2. Brotli copies in the image, sent by nginx; file times that come from the content
3. Everything a start needs asked for at once; a smaller seal
4. The same measurement again; the screens
5. The steps for the iPhone

## Required tests

- `web_files_test.dart`: the page asks at once for the app and for every font of `pubspec.yaml`, each once and with the kind of request the engine uses
- `web_speed.mjs` fails when the login does not show, a file is loaded twice, a file is missing, another server is called or the Content-Security-Policy refuses something
- On the production stack: `/app/` files arrive with Brotli, their own type and all security headers; a browser without Brotli gets gzip; an image without the Brotli copies still serves the app
- The Android tests pass unchanged

## Acceptance criteria

1. Measured the same way before and after on this computer, the first opening downloads at least 20% less and shows the login sooner; the next opening is not slower
2. The Content-Security-Policy of `/app/` is unchanged and no other server is called
3. The login shows in Arabic, right to left, in Readex Pro
4. An unchanged file keeps its ETag in the next release, and a changed one gets a new one
5. `flutter analyze` and `flutter test` pass
6. Moved to T-4MWZMZN6ZQAMF on 2026-12-31 (docs/decisions.md): on the same iPhone and network, a person measures the first and the next opening before and after (`docs/pwa-trial.md`, section 6)

## Checks

- `node mobile/tool/web_speed.mjs mobile/build/web`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`
- `docker compose -f deploy/docker-compose.prod.yml exec nginx nginx -t`

## Evidence

`tri/evidence/T-5N8P9S5EEV9PP-20261231.md`; the numbers are in [docs/pwa-trial.md](../../docs/pwa-trial.md), section 6 (2026-12-31, this computer).

- Criterion 1: first opening 11.6 → 9.1 s and 5.36 → 4.08 MB (24% less); the first one after a release 11.6 → 4.2 s and 5.36 → 1.11 MB; the next one about 2 s both times. Old and new in turn, three times each. Measured again for the evidence file: 11.3 → 9.0 s, after a release 11.1 → 4.1 s, the same sizes. One `web-speed-after` there ended with status 1: files were missing in the test folder that stood for the next release (not known why; the folder was complete in the runs before). It was packed again and the last run is the valid one.
- Criterion 2: on the production stack, run locally with demo data, the policy is the same text for Brotli and gzip; login and eleven more screens worked under it without an error, and `web_speed.mjs` found no other server.
- Criterion 3: seen in the screenshot of the login, Arabic, right to left, Readex Pro.
- Criterion 4: the engine has the same time and size in the image and in a second packing; a changed `main.dart.js` arrives at the next opening and only it is loaded.
- Criterion 5: `flutter analyze` is clean and `flutter test` passes (1,828 tests), on the code merged with `main`. The first recorded test run ended with status 1: it was two `flutter test` commands at once in `mobile/`, and one of them crashed on the shared `build/` folder (`PathExistsException`). The valid run is the later one, in one command.
- **Criterion 6 was not done: nobody has measured on an iPhone yet.** It needs a server, and there is no staging server yet. Hamza decided on 2026-12-31 to close the task without it; it is now part of T-4MWZMZN6ZQAMF. The steps are in docs/pwa-trial.md, section 6.
- Also tried with the test build of WebKit: with `preload` it loaded the fonts, and at the second opening the engine and the app, again, so there is no preload.
- To be confirmed by Hamza: which screens feel slow.
