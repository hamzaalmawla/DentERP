# Evidence: T-BK0VYWWDRZJW7

## Execution context (2026-12-31T12:12:48.646Z)

```json
{
  "command": [
    "docker",
    "compose",
    "-f",
    "deploy/docker-compose.yml",
    "run",
    "--rm",
    "--no-deps",
    "web",
    "sh",
    "-c",
    "ruff check . && ruff format --check ."
  ],
  "check": "lint",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 154,
  "outputSha256": "05a7bfd12a0337a65ec9b34fd99d2b81dcd9f4dd9b36611735975fcbe34caf7f",
  "durationMs": 1797,
  "context": {
    "capturedAt": "2026-12-31T12:12:48.646Z",
    "attempt": "f1b3770448e62668ce1fb8ad",
    "claimToken": "acae783700b5b31c3fadbff3d28572e79f9085e4",
    "commit": "7e29916c668cf1b2d2bb6612afcfd9cbc4b0fbce",
    "branch": "t-bk0vywwdrzjw7-tooth-letters",
    "tri": "3.3.0",
    "node": "v24.11.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-31T12:12:58.145Z)

```json
{
  "command": [
    "docker",
    "compose",
    "-f",
    "deploy/docker-compose.yml",
    "run",
    "--rm",
    "--no-deps",
    "web",
    "python",
    "manage.py",
    "makemigrations",
    "--check",
    "--dry-run"
  ],
  "check": "migrations",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 127,
  "outputSha256": "608e9eb5891e938c5074ee2f656c35a3bbf2191fd4292aba5dd59fe9c942de74",
  "durationMs": 8953,
  "context": {
    "capturedAt": "2026-12-31T12:12:58.145Z",
    "attempt": "f1b3770448e62668ce1fb8ad",
    "claimToken": "acae783700b5b31c3fadbff3d28572e79f9085e4",
    "commit": "7e29916c668cf1b2d2bb6612afcfd9cbc4b0fbce",
    "branch": "t-bk0vywwdrzjw7-tooth-letters",
    "tri": "3.3.0",
    "node": "v24.11.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-31T12:19:23.075Z)

```json
{
  "command": [
    "docker",
    "compose",
    "-f",
    "deploy/docker-compose.yml",
    "run",
    "--rm",
    "-e",
    "DJANGO_SETTINGS_MODULE=config.settings.test",
    "web",
    "pytest",
    "-q"
  ],
  "check": "backend-tests",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 9439,
  "outputSha256": "fd5b38765237a9d220897ef22928b2de2881496abf9ef8306e81e63b2aab12d3",
  "durationMs": 402764,
  "context": {
    "capturedAt": "2026-12-31T12:19:23.075Z",
    "attempt": "f1b3770448e62668ce1fb8ad",
    "claimToken": "acae783700b5b31c3fadbff3d28572e79f9085e4",
    "commit": "7e29916c668cf1b2d2bb6612afcfd9cbc4b0fbce",
    "branch": "t-bk0vywwdrzjw7-tooth-letters",
    "tri": "3.3.0",
    "node": "v24.11.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```
