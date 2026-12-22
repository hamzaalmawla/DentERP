# Evidence: T-DEKN1XH2PSDPH

## Execution context (2026-12-22T05:14:24.521Z)

```json
{
  "command": [
    "bash",
    "-c",
    "set -o pipefail; cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n"
  ],
  "check": "l10n",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 213,
  "outputSha256": "d89f5b18138c8001370674c61e05dee90c5fa5b53af37ad09b75413b1d511e4c",
  "durationMs": 6741,
  "context": {
    "capturedAt": "2026-12-22T05:14:24.521Z",
    "attempt": "4453171a987acc9d8368ff6d",
    "claimToken": "946eccd35b1a07afcac2e88d250f30e1ac268edb",
    "commit": "565d5965c306509776be9268aff534a42ba3c1af",
    "branch": "t-dekn1xh2psdph-offline-draft",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-22T05:14:36.355Z)

```json
{
  "command": [
    "bash",
    "-c",
    "set -o pipefail; cd mobile && flutter analyze --no-pub"
  ],
  "check": "analyze",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 96,
  "outputSha256": "89b69cf186e34f6692be58587fc5b65b28e8b5cfc68608e1fd26e99278966237",
  "durationMs": 11103,
  "context": {
    "capturedAt": "2026-12-22T05:14:36.355Z",
    "attempt": "4453171a987acc9d8368ff6d",
    "claimToken": "946eccd35b1a07afcac2e88d250f30e1ac268edb",
    "commit": "565d5965c306509776be9268aff534a42ba3c1af",
    "branch": "t-dekn1xh2psdph-offline-draft",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-22T05:14:49.003Z)

```json
{
  "command": [
    "bash",
    "-c",
    "set -o pipefail; cd mobile && flutter test --no-pub test/features/student/diagnosis | tail -3"
  ],
  "check": "test-diagnosis",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 477,
  "outputSha256": "e27960fcac3948a647f3e2394373d15e2e16df187a5558b60524775e8346b67d",
  "durationMs": 23857,
  "context": {
    "capturedAt": "2026-12-22T05:14:49.003Z",
    "attempt": "4453171a987acc9d8368ff6d",
    "claimToken": "946eccd35b1a07afcac2e88d250f30e1ac268edb",
    "commit": "565d5965c306509776be9268aff534a42ba3c1af",
    "branch": "t-dekn1xh2psdph-offline-draft",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-22T05:16:07.737Z)

```json
{
  "command": [
    "bash",
    "-c",
    "set -o pipefail; cd mobile && flutter test --no-pub -j 3 test/features/student test/core test/app_test.dart | tail -3"
  ],
  "check": "test-student-core",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 387,
  "outputSha256": "cc9daa1cf767247d5c8189f95b4d7b0b081178a9b2ca11893a44e57091284100",
  "durationMs": 77064,
  "context": {
    "capturedAt": "2026-12-22T05:16:07.737Z",
    "attempt": "4453171a987acc9d8368ff6d",
    "claimToken": "946eccd35b1a07afcac2e88d250f30e1ac268edb",
    "commit": "565d5965c306509776be9268aff534a42ba3c1af",
    "branch": "t-dekn1xh2psdph-offline-draft",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-22T05:16:36.229Z)

```json
{
  "command": [
    "bash",
    "-c",
    "set -o pipefail; cd mobile && flutter test --no-pub -j 3 test/shared test/tool test/features/auth test/features/maintenance test/features/notifications test/features/profile test/features/supervisor | tail -3"
  ],
  "check": "test-rest",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 241,
  "outputSha256": "833a3d2dca13628f11ce1305e72a3f20d6a35b8c51b5c83492c39d3d2fdbef9e",
  "durationMs": 105705,
  "context": {
    "capturedAt": "2026-12-22T05:16:36.229Z",
    "attempt": "4453171a987acc9d8368ff6d",
    "claimToken": "946eccd35b1a07afcac2e88d250f30e1ac268edb",
    "commit": "565d5965c306509776be9268aff534a42ba3c1af",
    "branch": "t-dekn1xh2psdph-offline-draft",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```
