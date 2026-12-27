# Evidence: T-8XKWN0JWPFYQX

## Execution context (2026-12-27T13:27:04.857Z)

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
    "-T",
    "web",
    "sh",
    "-c",
    "ruff check . && ruff format --check ."
  ],
  "check": "lint",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 152,
  "outputSha256": "4428e75e3d8c93812843dfadc82b401f5bed28bba07367fcd06c49a922459a06",
  "durationMs": 2206,
  "context": {
    "capturedAt": "2026-12-27T13:27:04.857Z",
    "attempt": "7e8b03fc01349b7038be2cc9",
    "claimToken": "f4ad5e0af21068d6c7bbe453e034f2be7cd77402",
    "commit": "e3197ce0062669927b4f8bddcdd0ee61e8a67301",
    "branch": "t-8xkwn0jwpfyqx-student-import-job",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-27T13:28:19.957Z)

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
    "-T",
    "web",
    "sh",
    "-c",
    "ruff check . && ruff format --check ."
  ],
  "check": "lint",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 152,
  "outputSha256": "ff64f30f3cd77f2c61c8f5aa1f562cb0e345daa9de8fa6174387128f187d63cb",
  "durationMs": 2008,
  "context": {
    "capturedAt": "2026-12-27T13:28:19.957Z",
    "attempt": "7e8b03fc01349b7038be2cc9",
    "claimToken": "f4ad5e0af21068d6c7bbe453e034f2be7cd77402",
    "commit": "e3197ce0062669927b4f8bddcdd0ee61e8a67301",
    "branch": "t-8xkwn0jwpfyqx-student-import-job",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-27T13:28:28.666Z)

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
    "-T",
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
  "outputBytes": 125,
  "outputSha256": "dade56d42d2264ba9d02dcb315a46b0d4bcc1e3006caaa83cefc9270ff91efe5",
  "durationMs": 8082,
  "context": {
    "capturedAt": "2026-12-27T13:28:28.666Z",
    "attempt": "7e8b03fc01349b7038be2cc9",
    "claimToken": "f4ad5e0af21068d6c7bbe453e034f2be7cd77402",
    "commit": "e3197ce0062669927b4f8bddcdd0ee61e8a67301",
    "branch": "t-8xkwn0jwpfyqx-student-import-job",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-27T13:28:37.245Z)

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
    "-T",
    "web",
    "python",
    "manage.py",
    "spectacular",
    "--validate",
    "--fail-on-warn",
    "--file",
    "/tmp/schema.yml"
  ],
  "check": "schema",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 105,
  "outputSha256": "1b20e3e7b773319a2646e507df633cb34f4bce27e1f0cd72122640356a91167b",
  "durationMs": 8025,
  "context": {
    "capturedAt": "2026-12-27T13:28:37.245Z",
    "attempt": "7e8b03fc01349b7038be2cc9",
    "claimToken": "f4ad5e0af21068d6c7bbe453e034f2be7cd77402",
    "commit": "e3197ce0062669927b4f8bddcdd0ee61e8a67301",
    "branch": "t-8xkwn0jwpfyqx-student-import-job",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-27T13:33:39.731Z)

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
    "-T",
    "-e",
    "DJANGO_SETTINGS_MODULE=config.settings.test",
    "web",
    "pytest",
    "-q",
    "-p",
    "no:cacheprovider"
  ],
  "check": "backend-tests",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 7898,
  "outputSha256": "4af1e6e40472fe02e3b8244b648881e46c42c5544d83c05280745b4614ea70e0",
  "durationMs": 301884,
  "context": {
    "capturedAt": "2026-12-27T13:33:39.731Z",
    "attempt": "7e8b03fc01349b7038be2cc9",
    "claimToken": "f4ad5e0af21068d6c7bbe453e034f2be7cd77402",
    "commit": "e3197ce0062669927b4f8bddcdd0ee61e8a67301",
    "branch": "t-8xkwn0jwpfyqx-student-import-job",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```
