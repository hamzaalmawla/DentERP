# Evidence: T-EBPRBGETRPCVJ

## Execution context (2026-12-31T10:16:03.295Z)

```json
{
  "command": [
    "python",
    "-c",
    "import re,os;s=open('docs/phone-check.md',encoding='utf-8').read();r=re.findall(r'^\\| (\\d+) \\|.*?\\| (Passed|\\*\\*Failed\\*\\*) \\|',s,re.M);f=re.findall(r'\\((figures/[^)]+)\\)',s);assert [int(a) for a,_ in r]==list(range(1,17));assert len(f)==7 and all(os.path.getsize('docs/'+x)>0 for x in f);print(len(r),'cases with a result,',sum(b=='Passed' for _,b in r),'passed;',len(f),'pictures exist')"
  ],
  "check": "phone-check-complete",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 53,
  "outputSha256": "b4fa2f6a893086365644572f00cac200e282a532ea2221806db7cb391c8963a8",
  "durationMs": 164,
  "context": {
    "capturedAt": "2026-12-31T10:16:03.295Z",
    "attempt": "57bdd7e50efa3bde96dee042",
    "claimToken": "fc59fae6bfaad5076e12f1dd8ce0bfc47eb90fb7",
    "commit": "6ff3c00a91602523590a015c6ededee176145cd1",
    "branch": "t-ebprbgetrpcvj-phone-check",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-31T10:16:08.998Z)

```json
{
  "command": [
    "docker",
    "exec",
    "spu-phonetest-web-1",
    "python",
    "manage.py",
    "shell",
    "-c",
    "from apps.media.models import MediaFile as M; q=M.objects.filter(id__gt=31).order_by('id'); [print(m.id, m.uploaded_by.username, m.owner_kind, m.owner_id, m.size, m.width, m.height, m.file.size==m.size) for m in q]; assert q.count()==7"
  ],
  "check": "photos-on-server",
  "exitStatus": 1,
  "signal": null,
  "error": null,
  "outputBytes": 1982,
  "outputSha256": "bcce99cd1e32311e550a75a78db085b8d767a6324ea2b61f1c67a631d5fa0e15",
  "durationMs": 5149,
  "context": {
    "capturedAt": "2026-12-31T10:16:08.998Z",
    "attempt": "57bdd7e50efa3bde96dee042",
    "claimToken": "fc59fae6bfaad5076e12f1dd8ce0bfc47eb90fb7",
    "commit": "6ff3c00a91602523590a015c6ededee176145cd1",
    "branch": "t-ebprbgetrpcvj-phone-check",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```
