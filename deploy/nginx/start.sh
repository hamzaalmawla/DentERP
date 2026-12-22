#!/bin/sh
# Starts nginx with the Let's Encrypt certificate and reloads it when certbot renews it. Before
# there is one, a self-signed certificate lets nginx start and answer Let's Encrypt's check.
set -eu

live=/etc/letsencrypt/live/site
tls=/etc/nginx/tls

copy_certificate() {
    cp -L "$live/fullchain.pem" "$live/privkey.pem" "$tls/"
}

changed() {
    [ -s "$live/fullchain.pem" ] && ! cmp -s "$live/fullchain.pem" "$tls/fullchain.pem"
}

mkdir -p "$tls"
if [ -s "$live/fullchain.pem" ]; then
    copy_certificate
else
    echo "No certificate yet: starting with a self-signed one (deploy/README.md, First setup)."
    openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -subj "/CN=$DOMAIN" \
        -addext "subjectAltName=DNS:$DOMAIN" \
        -keyout "$tls/privkey.pem" -out "$tls/fullchain.pem" 2>/dev/null
fi

while sleep 60; do
    if changed; then
        copy_certificate
        if nginx -t -q; then
            nginx -s reload
            echo "New certificate loaded."
        else
            echo "THE NEW CERTIFICATE WAS REFUSED: nginx keeps the old one." >&2
            : > "$tls/fullchain.pem" # try again in a minute
        fi
    fi
done &

exec /docker-entrypoint.sh nginx -g "daemon off;"
