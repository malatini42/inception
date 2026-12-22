#!/bin/sh
set -eu
case "$DOMAIN_NAME" in
    *[!a-zA-Z0-9.-]*|'') echo 'Invalid domain' >&2; exit 1 ;;
esac
# A private key belongs to one installation, never to the shared image.
if [ ! -s /etc/nginx/ssl/site.pem ] || [ ! -s /etc/nginx/ssl/site.key ]; then
    openssl req -newkey rsa:2048 -x509 -sha256 -days 365 -nodes \
        -out /etc/nginx/ssl/site.pem -keyout /etc/nginx/ssl/site.key \
        -subj "/CN=$DOMAIN_NAME" -addext "subjectAltName=DNS:$DOMAIN_NAME,DNS:localhost,IP:127.0.0.1"
fi
nginx -t
exec nginx -g 'daemon off;'
