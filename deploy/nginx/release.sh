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
publish() { # <folder of the image> <name in the volume>
    rm -rf "/srv/static/$2.new" "/srv/static/$2.old"
    cp -a "$1" "/srv/static/$2.new"
    if [ -d "/srv/static/$2" ]; then
        mv "/srv/static/$2" "/srv/static/$2.old"
    fi
    mv "/srv/static/$2.new" "/srv/static/$2"
    rm -rf "/srv/static/$2.old"
}
publish /app/staticfiles current
publish /srv/web-app web-app
echo "Settings checked; $(find /srv/static/current -type f | wc -l) static files published."
if [ -f /srv/static/web-app/index.html ]; then
    echo "The iPhone web app is at /app/."
else
    echo "This image has no iPhone web app: /app/ answers 404 (deploy/README.md, The web app)."
fi
