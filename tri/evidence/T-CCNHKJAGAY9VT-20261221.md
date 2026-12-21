# Evidence: T-CCNHKJAGAY9VT

## Execution context (2026-12-21T20:22:42.877Z)

```json
{
  "command": [
    "bash",
    "-c",
    "cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n"
  ],
  "check": "l10n",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 213,
  "outputSha256": "d89f5b18138c8001370674c61e05dee90c5fa5b53af37ad09b75413b1d511e4c",
  "durationMs": 5673,
  "context": {
    "capturedAt": "2026-12-21T20:22:42.877Z",
    "attempt": "4d7f4779ed66f9c23724fa14",
    "claimToken": "adb0ddc8f69f2e2c2bf4f3444d575c700c9221b7",
    "commit": "c3db729ac432929b9892d8892bbd0091823af9ee",
    "branch": "run/2026-12-21-maintenance-routing",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-21T20:22:53.175Z)

```json
{
  "command": [
    "bash",
    "-c",
    "cd mobile && flutter analyze"
  ],
  "check": "mobile-analyze",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 96,
  "outputSha256": "0306906e94255818e5468960a579844af960d86ee79f527d7c535a3767afea6d",
  "durationMs": 9743,
  "context": {
    "capturedAt": "2026-12-21T20:22:53.175Z",
    "attempt": "4d7f4779ed66f9c23724fa14",
    "claimToken": "adb0ddc8f69f2e2c2bf4f3444d575c700c9221b7",
    "commit": "c3db729ac432929b9892d8892bbd0091823af9ee",
    "branch": "run/2026-12-21-maintenance-routing",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-21T20:23:10.852Z)

```json
{
  "command": [
    "bash",
    "-c",
    "cd mobile && flutter test test/features/maintenance"
  ],
  "check": "mobile-test-maintenance",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 107596,
  "outputSha256": "46e68bbe73913515a76f2579a1a6bbdd59d375949b38704557314368d79982a8",
  "durationMs": 17086,
  "context": {
    "capturedAt": "2026-12-21T20:23:10.852Z",
    "attempt": "4d7f4779ed66f9c23724fa14",
    "claimToken": "adb0ddc8f69f2e2c2bf4f3444d575c700c9221b7",
    "commit": "c3db729ac432929b9892d8892bbd0091823af9ee",
    "branch": "run/2026-12-21-maintenance-routing",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-21T20:24:34.359Z)

```json
{
  "command": [
    "bash",
    "-c",
    "cd mobile && timeout 500 flutter test"
  ],
  "check": "mobile-test-all",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 1260448,
  "outputSha256": "6b499ef8edf27d8302e9cd4fbe213e816437535187abf2bd26574efeba6590ac",
  "durationMs": 82920,
  "context": {
    "capturedAt": "2026-12-21T20:24:34.359Z",
    "attempt": "4d7f4779ed66f9c23724fa14",
    "claimToken": "adb0ddc8f69f2e2c2bf4f3444d575c700c9221b7",
    "commit": "c3db729ac432929b9892d8892bbd0091823af9ee",
    "branch": "run/2026-12-21-maintenance-routing",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```
