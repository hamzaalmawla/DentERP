# Evidence: T-FNQASF17HSFES

## Execution context (2026-12-22T04:37:29.676Z)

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
  "durationMs": 19949,
  "context": {
    "capturedAt": "2026-12-22T04:37:29.676Z",
    "attempt": "42b5f75b570a362915b79f4a",
    "claimToken": "2b2886228da5982fee94930341df29b0612cd8be",
    "commit": "e3d1a2f783f4eb78e4c42921c2ce4de711cc1cf3",
    "branch": "run/2026-12-22-student-routing",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-22T04:38:28.347Z)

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
  "outputBytes": 97,
  "outputSha256": "088189c70d14f5473bed0572e5e814dbc1165645196806002f95cae725524450",
  "durationMs": 54894,
  "context": {
    "capturedAt": "2026-12-22T04:38:28.347Z",
    "attempt": "42b5f75b570a362915b79f4a",
    "claimToken": "2b2886228da5982fee94930341df29b0612cd8be",
    "commit": "e3d1a2f783f4eb78e4c42921c2ce4de711cc1cf3",
    "branch": "run/2026-12-22-student-routing",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-22T04:40:16.611Z)

```json
{
  "command": [
    "bash",
    "-c",
    "set -o pipefail; cd mobile && timeout 280 flutter test --no-pub -j 3 test/features/student test/core"
  ],
  "check": "test-student-core",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 587418,
  "outputSha256": "4c2d9c9ebecc60a12f7cec707d3dc5dada80bc03b3e287ff5156bd0f4a4d7a1b",
  "durationMs": 164713,
  "context": {
    "capturedAt": "2026-12-22T04:40:16.611Z",
    "attempt": "42b5f75b570a362915b79f4a",
    "claimToken": "2b2886228da5982fee94930341df29b0612cd8be",
    "commit": "e3d1a2f783f4eb78e4c42921c2ce4de711cc1cf3",
    "branch": "run/2026-12-22-student-routing",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-22T04:41:05.111Z)

```json
{
  "command": [
    "bash",
    "-c",
    "set -o pipefail; cd mobile && timeout 280 flutter test --no-pub -j 3 test/features/auth/ test/features/maintenance/ test/features/notifications/ test/features/profile/ test/features/supervisor/ test/shared/ test/tool/ test/app_test.dart "
  ],
  "check": "test-rest",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 825247,
  "outputSha256": "1ee3b0c27abe1c3a91d7691bd8bd3d796183d9d4f14444cec02296da675d1b47",
  "durationMs": 213393,
  "context": {
    "capturedAt": "2026-12-22T04:41:05.111Z",
    "attempt": "42b5f75b570a362915b79f4a",
    "claimToken": "2b2886228da5982fee94930341df29b0612cd8be",
    "commit": "e3d1a2f783f4eb78e4c42921c2ce4de711cc1cf3",
    "branch": "run/2026-12-22-student-routing",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```
