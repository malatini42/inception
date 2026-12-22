#!/bin/sh
set -eu
# Keep the CLI and the PHP workers under the same unprivileged user.
site() {
    su-exec site env HOME=/home/site wp --skip-plugins --skip-themes "$@"
}
chown site:www-data .
if [ ! -f wp-includes/version.php ] || [ -f .copying-core ]; then
    touch .copying-core
    su-exec site cp -R /opt/wordpress/. .
    rm -f .copying-core
fi
if [ ! -f wp-config.php ] || [ -f .configuring-site ]; then
    touch .configuring-site
    site config create --dbname="$WP_DATABASE_NAME" --dbuser="$WP_DATABASE_USR" \
        --dbpass="$WP_DATABASE_PWD" --dbhost="$MYSQL_HOST" --dbcharset=utf8mb4 --skip-salts --force
    for key in AUTH_KEY SECURE_AUTH_KEY LOGGED_IN_KEY NONCE_KEY AUTH_SALT SECURE_AUTH_SALT LOGGED_IN_SALT NONCE_SALT; do
        value=$(php -r 'echo bin2hex(random_bytes(48));')
        site config set "$key" "$value" --quiet
    done
    chmod 600 wp-config.php
    rm -f .configuring-site
fi
if ! site core is-installed; then
    site core install --url="$SITE_URL" --title="$WP_TITLE" --admin_user="$WP_ADMIN_USR" \
        --admin_password="$WP_ADMIN_PWD" --admin_email="$WP_ADMIN_EMAIL" --skip-email
    site theme activate inspiro
fi
if ! site user get "$WP_USR" --field=ID >/dev/null 2>&1; then
    site user create "$WP_USR" "$WP_EMAIL" --role=author --user_pass="$WP_PWD"
fi
exec php-fpm84 --nodaemonize
