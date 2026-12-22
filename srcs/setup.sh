#!/bin/sh
set -eu
cd "$(dirname "$0")"
[ ! -e .env ] || exit 0
umask 077
tmp=$(mktemp .env.XXXXXX)
trap 'rm -f "$tmp"' EXIT
while IFS= read -r entry || [ -n "$entry" ]; do
    case "$entry" in
        *_PWD=*)
            password=$(openssl rand -hex 24)
            [ "${#password}" -eq 48 ] || exit 1
            printf '%s=%s\n' "${entry%%=*}" "$password"
            ;;
        *) printf '%s\n' "$entry" ;;
    esac
done <.env.example >"$tmp"
# Publish only the complete file, without replacing an existing configuration.
ln "$tmp" .env
