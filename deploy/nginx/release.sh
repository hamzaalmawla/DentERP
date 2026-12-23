#!/bin/sh
# One-off service "release", in the backend image, at every start of the stack.
set -eu

fail() {
    echo "NOT STARTED: $1 See deploy/README.md." >&2
    exit 1
}

# 1. .env starts as a copy of .env.example, whose values are public. Never run with them.
case "${DJANGO_SETTINGS_MODULE:-}" in
    config.settings.staging | config.settings.prod) ;;
    *) fail "DJANGO_SETTINGS_MODULE must be config.settings.staging or config.settings.prod." ;;
esac
for name in DJANGO_SECRET_KEY JWT_SIGNING_KEY POSTGRES_PASSWORD S3_ACCESS_KEY_ID \
    S3_SECRET_ACCESS_KEY GARAGE_RPC_SECRET GARAGE_ADMIN_TOKEN; do
    value=$(printenv "$name" || true)
    [ -n "$value" ] || fail "$name is empty."
    if grep -Fxq "$name=$value" /env.example; then
        fail "$name still has the value of .env.example."
    fi
done

# 2. nginx serves the static files of this image, whatever the volume held before.
rm -rf /srv/static/new /srv/static/old
cp -a /app/staticfiles /srv/static/new
if [ -d /srv/static/current ]; then
    mv /srv/static/current /srv/static/old
fi
mv /srv/static/new /srv/static/current
rm -rf /srv/static/old
echo "Settings checked; $(find /srv/static/current -type f | wc -l) static files published."
