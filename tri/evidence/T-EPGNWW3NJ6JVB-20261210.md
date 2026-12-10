# Evidence: T-EPGNWW3NJ6JVB

## Execution context (2026-12-10T13:52:25.119Z)

```json
{
  "command": [
    "bash",
    "-c",
    "export PATH=\"$HOME/dev/flutter/bin:$PATH\"; cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n"
  ],
  "check": "merge-arb",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 213,
  "outputSha256": "d89f5b18138c8001370674c61e05dee90c5fa5b53af37ad09b75413b1d511e4c",
  "durationMs": 3751,
  "context": {
    "capturedAt": "2026-12-10T13:52:25.119Z",
    "attempt": "9b8baf74aa817e22bdfbb77c",
    "claimToken": "f416deef76cb085ed15bc65a9e246c859f4c3de9",
    "commit": "af4a901522b23bd6392bbdef46e159da0d7c4511",
    "branch": "t-epgnww3nj6jvb-work",
    "tri": "3.3.0",
    "node": "v24.11.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-10T13:52:37.040Z)

```json
{
  "command": [
    "bash",
    "-c",
    "export PATH=\"$HOME/dev/flutter/bin:$PATH\"; cd mobile && dart run build_runner build --delete-conflicting-outputs && git status --porcelain -- lib/shared/models"
  ],
  "check": "build-runner",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 960,
  "outputSha256": "cad958803967169c59b122f6d7eeafb0785de241279c8f0481c67010de61459b",
  "durationMs": 11455,
  "context": {
    "capturedAt": "2026-12-10T13:52:37.040Z",
    "attempt": "9b8baf74aa817e22bdfbb77c",
    "claimToken": "f416deef76cb085ed15bc65a9e246c859f4c3de9",
    "commit": "af4a901522b23bd6392bbdef46e159da0d7c4511",
    "branch": "t-epgnww3nj6jvb-work",
    "tri": "3.3.0",
    "node": "v24.11.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-10T13:52:49.565Z)

```json
{
  "command": [
    "bash",
    "-c",
    "export PATH=\"$HOME/dev/flutter/bin:$PATH\"; cd mobile && flutter analyze"
  ],
  "check": "analyze",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 495,
  "outputSha256": "04d4ac458cdb39210355d020ac9db24f96ed8bfadd00cc358e112ea785259125",
  "durationMs": 12006,
  "context": {
    "capturedAt": "2026-12-10T13:52:49.565Z",
    "attempt": "9b8baf74aa817e22bdfbb77c",
    "claimToken": "f416deef76cb085ed15bc65a9e246c859f4c3de9",
    "commit": "af4a901522b23bd6392bbdef46e159da0d7c4511",
    "branch": "t-epgnww3nj6jvb-work",
    "tri": "3.3.0",
    "node": "v24.11.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-10T13:53:09.773Z)

```json
{
  "command": [
    "bash",
    "-c",
    "export PATH=\"$HOME/dev/flutter/bin:$PATH\"; cd mobile && flutter test test/shared/models && flutter test"
  ],
  "check": "test",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 79859,
  "outputSha256": "f3fe44f5a0e9afa5e4ebd4c3e19d047e2cbe4f6afe3d310ed59184a4842d1fd3",
  "durationMs": 19706,
  "context": {
    "capturedAt": "2026-12-10T13:53:09.773Z",
    "attempt": "9b8baf74aa817e22bdfbb77c",
    "claimToken": "f416deef76cb085ed15bc65a9e246c859f4c3de9",
    "commit": "af4a901522b23bd6392bbdef46e159da0d7c4511",
    "branch": "t-epgnww3nj6jvb-work",
    "tri": "3.3.0",
    "node": "v24.11.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```
