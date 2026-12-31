# Runbook: staging and production

Staging and production run [docker-compose.prod.yml](docker-compose.prod.yml), as two separate
stacks that can share one server (system design, section 12). For development see the
[main README](../README.md).

Run every command on the server, in the `deploy` folder of the stack. They use this shortcut:

```bash
dc() { docker compose -f docker-compose.prod.yml "$@"; }
```

## What a person must provide

| What | Where it goes | State |
| --- | --- | --- |
| Linux server (4 vCPU, 8 GB RAM, about 200 GB disk) with Docker Engine 25 and Compose 2.24 or newer; ports 80 and 443 open | | To be confirmed |
| Host names, with a DNS A record to the server | `DOMAIN` | To be confirmed |
| A second IPv4 address, when staging and production run on the same server | `PUBLIC_IP` | To be confirmed |
| Contact address for Let's Encrypt, from someone who accepts its terms | step 5 | To be confirmed |
| The backend image: GitHub's registry (ghcr.io), public or private. Private also needs a login that can read it on the server | [The staging workflow](#the-staging-workflow), `BACKEND_IMAGE` | To be decided |
| The GitHub environment `staging`, its secrets, and the variable `STAGING_DEPLOY` | [The staging workflow](#the-staging-workflow) | To be created |
| Storage away from the server for backups (S3, SFTP or anything else [rclone](https://rclone.org/overview/) knows), and its access key | rclone file, `BACKUP_TARGET` | To be confirmed |
| A safe place, not the server, for a copy of `BACKUP_ENCRYPTION_KEY` | password manager | To be confirmed |
| Mail server and its login | `EMAIL_*`, `DEFAULT_FROM_EMAIL` | To be confirmed |
| Sentry project and its DSN (without it no error reports are sent). In the project, turn on "Prevent Storing of IP Addresses" | `SENTRY_DSN` | To be confirmed |
| Firebase service account key file (without it no push is sent) | `FIREBASE_KEY_FILE` | To be confirmed |

The other secrets are generated in step 2. No secret is ever committed or sent in a chat.

## The staging workflow

`.github/workflows/deploy-staging.yml` runs on every merge to `main` that changes `backend/`,
`mobile/` or `deploy/`, and by hand (Actions, deploy-staging, Run workflow). It builds the image with the iPhone web app in it, starts this stack
with it (migrations, web, worker), publishes it under the full commit ID, and does [Deploy](#deploy)
on the staging server. Production is never deployed by it.

The **repository variable `STAGING_DEPLOY`** (Settings, Secrets and variables, Actions, Variables) is
the switch. Until it exists nothing is published or deployed, and the run stays green and says so.

| `STAGING_DEPLOY` | What happens |
| --- | --- |
| not set, or anything else | the image is built and started, then thrown away |
| `publish` | it is also published |
| `on` | staging is also deployed |

The owner of the repository sets it up once (a collaborator cannot), in this order:

1. **Decide who may see the image**, before anything is published. It holds the code, which is public
   already, and no secret. GitHub's documentation says both that a new package is private and that one
   made by a workflow takes the visibility of its repository, which is public. **A public package can
   never be made private again.**
   - Public: the server needs no login. After the first publish, check the package's page.
   - Private: first push any small image by hand as `ghcr.io/<owner>/spu-dental-backend:first`. On the
     package's page check that it is private, and under "Manage Actions access" give this repository
     the role Write. On the server, `docker login ghcr.io` with a token that can only read packages.

2. **Publish the first image:** set `STAGING_DEPLOY` to `publish` and run the workflow by hand. The
   image is `ghcr.io/<owner>/spu-dental-backend:<commit ID>`; use it as `BACKEND_IMAGE` below.

3. **Prepare the server:** the whole [First setup](#first-setup), in `/srv/spu-dental/staging/deploy`,
   until its last check passes. The workflow makes a backup before each deploy and stops if it fails.
   The user it logs in as owns that folder and may use Docker. Such a user controls the whole server,
   production too if it is on the same one, so keep its key only in GitHub.

4. **Make a key pair** for the workflow only: `ssh-keygen -t ed25519 -N "" -f staging-deploy`. The
   content of `staging-deploy.pub` goes into that user's `~/.ssh/authorized_keys` on the server.

5. **Create the environment** `staging` (Settings, Environments). Under "Deployment branches and tags"
   allow only the branch `main`: without this rule a workflow on any branch could read the secrets.
   Add these *environment* secrets, not repository secrets:

   | Secret | Value |
   | --- | --- |
   | `SSH_HOST` | name or address of the server |
   | `SSH_USER` | the user of step 3 |
   | `SSH_PRIVATE_KEY` | the whole file `staging-deploy`; then delete the file |
   | `SSH_KNOWN_HOSTS` | the line `ssh-keyscan -t ed25519 <SSH_HOST>` prints (with `-p <port>` if it is not 22). Compare its fingerprint (`ssh-keygen -lf <file>`) with that of `/etc/ssh/ssh_host_ed25519_key.pub`, read in the provider's console |
   | `SSH_PORT` | only if it is not 22 |

6. **Switch it on:** set `STAGING_DEPLOY` to `on` and run the workflow by hand.

The logs of this repository are public, so the workflow prints only its own steps. What the server
answers is in `deploy.log` in the `deploy` folder. In `.env` it changes only `BACKEND_IMAGE`: add a
release's new variables by hand before it is merged. To stop deploys for a while, for example after
a roll back, set `STAGING_DEPLOY` to `publish`.

## First setup

1. **Folder.** Copy this repository's `deploy/` folder to `/srv/spu-dental/staging/deploy`
   (or `production`), and go there. Take it from a checkout made on Linux, not on Windows: Git for
   Windows changes the line endings, and the stack then no longer notices a secret that still has its
   value from `.env.example` (T-47GPSDZSVG96W). `grep -c $'\r' .env.example` must say 0.

2. **Settings.** Make `.env` and generate the secrets:

   ```bash
   cp .env.example .env && chmod 600 .env
   for name in DJANGO_SECRET_KEY JWT_SIGNING_KEY POSTGRES_PASSWORD S3_SECRET_ACCESS_KEY \
       GARAGE_RPC_SECRET GARAGE_ADMIN_TOKEN BACKUP_ENCRYPTION_KEY; do
     sed -i "s|^$name=.*|$name=$(openssl rand -hex 32)|" .env
   done
   sed -i "s|^S3_ACCESS_KEY_ID=.*|S3_ACCESS_KEY_ID=GK$(openssl rand -hex 12)|" .env
   ```

   Then edit `.env`:

   | Variable | Value |
   | --- | --- |
   | `STACK_NAME` | `spu-dental-staging` or `spu-dental-production`. Never the same for two stacks |
   | `DJANGO_SETTINGS_MODULE` | `config.settings.staging` or `config.settings.prod` |
   | `DOMAIN`, `PUBLIC_IP`, `BACKEND_IMAGE` | see the table above |
   | `WEB_WORKERS`, `LOGIN_WORKERS` | 3 and 4 suit 4 CPUs. `LOGIN_WORKERS` is the number of CPUs: these processes only check passwords, so that a class logging in at once does not stop the others |
   | `GARAGE_CAPACITY_GB` | the disk space photos may use, e.g. `100` |
   | `EMAIL_*`, `DEFAULT_FROM_EMAIL` | the mail server |
   | `FIREBASE_KEY_FILE` | path of the key file; also set `FIREBASE_CREDENTIALS_FILE=/run/secrets/firebase.json`. User 1000 must be able to read the file |

   `DJANGO_ALLOWED_HOSTS`, `DJANGO_CSRF_TRUSTED_ORIGINS` and `S3_PUBLIC_ENDPOINT_URL` come from
   `DOMAIN`; their lines in `.env` are ignored. The stack does not start while a secret is empty
   or still has its value from `.env.example`.

3. **Backups.** Describe the off-server storage in an [rclone file](https://rclone.org/docs/)
   outside this folder, for example `/srv/spu-dental/staging/rclone.conf`, `chmod 600`:

   ```ini
   [offsite]
   type = s3
   provider = Other
   endpoint = https://storage.example.org
   access_key_id = ...
   secret_access_key = ...
   ```

   Set `BACKUP_RCLONE_CONF_FILE` to its path and `BACKUP_TARGET` to `offsite:<bucket>/staging`
   (another path for each stack: a stack takes the photos it does not have out of the copy).
   **Copy `BACKUP_ENCRYPTION_KEY` to a safe place away from the
   server now:** without it no backup can be read, by anyone.

4. **Start.**

   ```bash
   dc run --rm migrate
   dc up -d
   dc up -d --wait nginx web web-login worker
   dc run --rm web python manage.py seed_defaults
   dc run --rm web python manage.py seed_academics
   dc run --rm web python manage.py createsuperuser
   ```

   Staging only, the demo data: `dc run --rm web python manage.py seed_demo`.

5. **Certificate.** Until now nginx uses a self-signed one. The DNS name must already point here.
   The first command only tests; the second accepts Let's Encrypt's terms, so a person runs it:

   ```bash
   dc run --rm --entrypoint certbot certbot certonly --webroot -w /var/www/acme \
     --cert-name site -d <DOMAIN> --register-unsafely-without-email --agree-tos --dry-run
   dc run --rm --entrypoint certbot certbot certonly --webroot -w /var/www/acme \
     --cert-name site -d <DOMAIN> -m <contact address> --no-eff-email
   ```

   Keep `--cert-name site`: nginx looks for that name. It loads the certificate within a minute.

6. **Check.**

   ```bash
   curl -i https://<DOMAIN>/health/      # 200
   curl -i http://<DOMAIN>/              # 301 to https
   dc exec backup backup                 # ends with BACKUP DONE
   dc ps                                 # every service healthy; beat and certbot after about 5 minutes
   ```

   Then restore that backup once ([Restore](#restore), steps 1 and 2), before real use (NFR-04).

## Deploy

Staging: the workflow does this. By hand, and for production:

1. Copy the `deploy/` folder of the release over the old one (`.env` is not in it and stays) and set
   `BACKEND_IMAGE` in `.env` to the new tag. Note the old tag.
2. Run, stopping at the first error:

   ```bash
   dc pull
   dc exec backup backup
   dc run --rm migrate
   dc up -d --remove-orphans
   dc restart nginx
   dc up -d --wait nginx web web-login worker
   ```

The migrations run in the new image while the old version still answers, so a migration must not
break the old code: remove a column one release after the code stopped using it. The site is away
for some seconds while `web` is replaced. Each start publishes the static files of the image.
nginx reads its files in `deploy/nginx/` only when it starts, hence the restart; after a change in
`garage/garage.toml`, also `dc restart storage`.

## The web app

The iPhone app is a web app at `https://<DOMAIN>/app/`. It has no image or setting of its own: its build is
inside the backend image, so a deploy or a roll back always changes the API and the app together. The start of
the stack publishes it like the static files, and `dc logs release` says whether the image has one. A phone gets
a new release the next time the app is opened. The staging workflow does all this. To build such an image by hand:

```bash
cd mobile && flutter build web --release --no-web-resources-cdn --base-href /app/ --dart-define=API_BASE_URL=/api/v1/ && cd ..
docker build --target prod --build-context web-app=mobile/build/web --tag <image> backend
```

The image build runs `backend/pack_web_app.sh` on the app: a Brotli copy of each large file, which nginx sends to every
browser that takes it (the others get gzip), and a file time that comes from the content, so that a phone does not load again
what a release did not change. To check a stack: `curl -skI -H "Accept-Encoding: br" https://<DOMAIN>/app/main.dart.js` must
say `Content-Encoding: br`.

Without `--build-context` the image works too, and `/app/` answers 404. nginx sends a strict
`Content-Security-Policy` for `/app/`: a feature that needs another server or an inline script has to change it in
`nginx/templates/default.conf.template`, on purpose.

## Roll back

1. Set `BACKEND_IMAGE` in `.env` to the old tag.
2. `dc up -d --wait nginx web web-login worker`

The database keeps the new migrations, which the old code normally does not notice. If it does,
reverse them *before* step 1, with the new image:
`dc run --rm web python manage.py migrate <app> <last migration of the old release>`. If they
cannot be reversed, restore the backup made during the deploy; what was entered since is lost.

## Backup

Every night at `BACKUP_TIME` (02:00, Damascus) the service `backup` dumps the database, reads the
dump back to check it, and copies new photos. rclone encrypts every file and its name before it
leaves the server. After a good backup, what is older than `BACKUP_KEEP_DAYS` (30) days is removed:
dumps, and photos that are no longer in the storage. Photos still in use are always in the copy.

```bash
dc exec backup backup          # one now; exit status 0 only if it is stored and checked
dc exec backup restore list    # what there is
dc logs --since 24h backup     # the last night
```

The server can also delete its backups. If the storage provider offers versioning or object lock,
turn it on.

### If a backup fails

The log says `BACKUP FAILED` with the reason above it, `dc ps` shows `backup` as unhealthy (also
after 26 hours without a backup), and `dc exec backup backup` ends with a status other than 0.
Old backups are not removed while new ones fail.

1. `dc logs --since 48h backup` and read the first `ERROR` or `CRITICAL`.
2. Usual reasons: `BACKUP_TARGET` or the key is empty; the storage's access key expired (it can say
   "is a file not a directory") or it is full; no network; the disk of the server is full (`df -h`).
   A backup that stays at `Database: sending` cannot reach the storage: in a trial it took 8
   to 13 minutes until it said so, and longer when the storage did not answer at all.
3. Fix it. After a change in `.env` or the rclone file: `dc up -d --force-recreate backup`.
4. `dc exec backup backup` until it says `BACKUP DONE`. Do not deploy before.

Never change `BACKUP_ENCRYPTION_KEY` for the same `BACKUP_TARGET`: older backups would no longer
be listed or removed. Use a new path with the new key, and keep the old key for 30 days.

## Restore

A restore never overwrites anything: the database goes into a new one, under a name you choose.

1. Choose a backup, and restore it:

   ```bash
   dc exec backup restore list
   dc exec backup restore db 20270115T230000Z.dump restore_test
   ```

   An empty list is not always an empty storage: with a wrong `BACKUP_ENCRYPTION_KEY` or
   `BACKUP_TARGET` it is empty too, without an error (T-6G88E9JTHY1FS). Check both before anything else.

2. Look at it: `dc exec db sh -c 'psql -U "$POSTGRES_USER" restore_test'`. For a test, stop here
   and remove it: `dc exec db sh -c 'dropdb -U "$POSTGRES_USER" restore_test'`.

3. To go live with it:

   ```bash
   dc stop nginx web web-login worker beat
   # set POSTGRES_DB=restore_test in .env (better: a name with the date)
   dc up -d
   dc up -d --wait nginx web web-login worker
   ```

   The old database is still there under its old name.

4. Missing photos: `dc exec backup restore photos` copies back every photo the storage no longer
   has. For photos that were removed before the last backup, add the night `restore list` shows:
   `dc exec backup restore photos 20270115T230000Z`. It says `RESTORED` also when it found nothing to
   copy (T-6G88E9JTHY1FS): compare the number of photos in `restore list` with
   `dc exec backup sh -c 'rclone --config /etc/rclone.conf size "storage:$S3_BUCKET"'`.

**On a new server:** first setup, steps 1 to 3, with the *old* `BACKUP_ENCRYPTION_KEY`, `BACKUP_TARGET`
and rclone file. Then `dc up -d backup`, the restore above with the photos, and the rest of the first setup
without the seeds and the superuser.

**A trial on another server while the old one still runs:** both would use the same `BACKUP_TARGET`, and the
new stack's nightly backup would take the photos it does not have out of the current copy, into
`photos-removed`. So run `dc stop backup` on the new stack as soon as the photos are back, and remove the
stack after the trial.

## Certificate renewal

`certbot` tries twice a day and renews long before the end; nginx loads the new certificate within
a minute. If `dc ps` shows `certbot` as unhealthy, there is no certificate or it ends within 7 days:

```bash
dc logs --tail 50 certbot
dc exec certbot certbot renew --dry-run
```

Usual reasons: port 80 is closed, or the DNS name no longer points here.
