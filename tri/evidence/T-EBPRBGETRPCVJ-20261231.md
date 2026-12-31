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

## Execution context (2026-12-31T10:16:24.280Z)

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
    "import boto3,os; from apps.media.models import MediaFile as M; e=os.environ; s=boto3.client('s3',endpoint_url=e['S3_ENDPOINT_URL'],region_name=e['S3_REGION'],aws_access_key_id=e['S3_ACCESS_KEY_ID'],aws_secret_access_key=e['S3_SECRET_ACCESS_KEY']); q=list(M.objects.filter(id__gt=31).order_by('id')); r=[(m,s.head_object(Bucket=e['S3_BUCKET'],Key=str(m.file))['ContentLength']) for m in q]; [print(m.id,m.uploaded_by.username,m.owner_kind,m.owner_id,m.width,m.height,n,'bytes in storage') for m,n in r]; assert len(r)==7 and all(m.size==n for m,n in r)"
  ],
  "check": "photos-on-server",
  "exitStatus": 0,
  "signal": null,
  "error": null,
  "outputBytes": 1128,
  "outputSha256": "a11511287bd8feb32521fef2990e5ac623143dbd6bc43bb5ded28b2c9f810cec",
  "durationMs": 6309,
  "context": {
    "capturedAt": "2026-12-31T10:16:24.280Z",
    "attempt": "57bdd7e50efa3bde96dee042",
    "claimToken": "fc59fae6bfaad5076e12f1dd8ce0bfc47eb90fb7",
    "commit": "ea75a293bf6b10cd2fbfb8d47b636600d7cb4bdb",
    "branch": "t-ebprbgetrpcvj-phone-check",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```

## Execution context (2026-12-31T10:16:25.121Z)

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
  "durationMs": 190,
  "context": {
    "capturedAt": "2026-12-31T10:16:25.121Z",
    "attempt": "57bdd7e50efa3bde96dee042",
    "claimToken": "fc59fae6bfaad5076e12f1dd8ce0bfc47eb90fb7",
    "commit": "ea75a293bf6b10cd2fbfb8d47b636600d7cb4bdb",
    "branch": "t-ebprbgetrpcvj-phone-check",
    "tri": "3.3.0",
    "node": "v22.18.0",
    "platform": "win32-x64",
    "probes": []
  }
}
```
