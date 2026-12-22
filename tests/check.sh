#!/bin/sh
set -eu
for file in srcs/setup.sh srcs/requirements/*/script/*.sh srcs/requirements/nginx/configure.sh tests/*.sh; do
    sh -n "$file"
done
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp srcs/.env.example srcs/setup.sh "$tmp"
mkdir "$tmp/bin"
printf '#!/bin/sh\nexit 1\n' >"$tmp/bin/openssl"
chmod +x "$tmp/bin/openssl"
if PATH="$tmp/bin:$PATH" sh "$tmp/setup.sh"; then exit 1; fi
[ ! -e "$tmp/.env" ]
sh "$tmp/setup.sh"
cp "$tmp/.env" "$tmp/first"
sh "$tmp/setup.sh"
cmp "$tmp/first" "$tmp/.env"
[ "$(grep -c '_PWD=[a-f0-9]\{48\}$' "$tmp/.env")" -eq 4 ]
[ "$(grep '_PWD=' "$tmp/.env" | cut -d= -f2 | sort -u | wc -l)" -eq 4 ]
docker compose --env-file "$tmp/.env" -f srcs/docker-compose.yml config --quiet
if WP_DATABASE_PWD='' docker compose --env-file "$tmp/.env" -f srcs/docker-compose.yml config --quiet 2>/dev/null; then
    echo 'Empty password accepted' >&2
    exit 1
fi
echo 'Shell syntax, configuration, generated passwords and repeated setup passed.'
