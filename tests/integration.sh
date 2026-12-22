#!/bin/sh
set -eu
tmp=$(mktemp -d)
project="inception-test-$(openssl rand -hex 6)"
compose() {
    docker compose -p "$project" --env-file "$tmp/.env" -f srcs/docker-compose.yml "$@"
}
cleanup() {
    compose down -v --remove-orphans --rmi local || true
    rm -rf "$tmp"
}
trap cleanup EXIT
cp srcs/.env.example srcs/setup.sh "$tmp"
sh "$tmp/setup.sh"
export DOMAIN_NAME=localhost HTTPS_PORT="${TEST_PORT:-18443}" WP_TITLE="Inception test"
export WP_ADMIN_USR=webmaster WP_USR=editor
site() {
    compose exec -T wordpress su-exec site env HOME=/home/site wp --skip-plugins --skip-themes "$@"
}
check() {
    compose exec -T nginx cat /etc/nginx/ssl/site.pem >"$tmp/current.pem"
    if [ ! -f "$tmp/site.pem" ]; then cp "$tmp/current.pem" "$tmp/site.pem"; fi
    cmp "$tmp/current.pem" "$tmp/site.pem"
    curl --cacert "$tmp/site.pem" -fsS --max-time 10 "https://127.0.0.1:$HTTPS_PORT/wp-login.php" >"$tmp/login"
    grep -q 'loginform' "$tmp/login"
    [ "$(site option get blogname)" = "$WP_TITLE" ]
    [ "$(site user get "$WP_USR" --field=roles)" = author ]
    [ "$(site user get "$WP_ADMIN_USR" --field=roles)" = administrator ]
    [ "$(site user list --format=count)" = 2 ]
    site theme is-active inspiro
    [ "$(site option get siteurl)" = "https://localhost:$HTTPS_PORT" ]
    [ "$(compose exec -T wordpress stat -c %a wp-config.php)" = 600 ]
}
compose up --build -d --wait --wait-timeout 120
check
site option add inception_test "$project"
compose down
compose up -d --wait --wait-timeout 120
check
[ "$(site option get inception_test)" = "$project" ]
echo 'HTTPS, accounts, theme, restart and persistent data passed.'
