#!/bin/sh
set -eu
mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld /var/lib/mysql
# Only retry provisioning on volumes initialized by this script.
marker=/var/lib/mysql/.inception-provisioning
if [ ! -d /var/lib/mysql/mysql ] || [ -f "$marker" ]; then
    case "$WP_DATABASE_NAME:$WP_DATABASE_USR" in
        *[!a-zA-Z0-9_:]*|*:*:*) echo 'Invalid database identifier' >&2; exit 1 ;;
    esac
    # Provision through a private socket before accepting network connections.
    touch "$marker"
    if [ ! -d /var/lib/mysql/mysql ]; then
        mariadb-install-db --user=mysql --datadir=/var/lib/mysql --skip-test-db >/dev/null
    fi
    mariadbd --user=mysql --skip-networking &
    pid=$!
    trap 'kill "$pid" 2>/dev/null || true' EXIT
    mariadb-admin --wait=30 ping --silent
    # Quote literal apostrophes with backslash escaping disabled for this session.
    root_pwd=$(printf %s "$MYSQL_ROOT_PWD" | sed "s/'/''/g")
    user_pwd=$(printf %s "$WP_DATABASE_PWD" | sed "s/'/''/g")
    mariadb <<SQL
SET SESSION sql_mode='NO_BACKSLASH_ESCAPES';
CREATE DATABASE IF NOT EXISTS \`$WP_DATABASE_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '$WP_DATABASE_USR'@'%' IDENTIFIED BY '$user_pwd';
ALTER USER '$WP_DATABASE_USR'@'%' IDENTIFIED BY '$user_pwd';
GRANT ALL PRIVILEGES ON \`$WP_DATABASE_NAME\`.* TO '$WP_DATABASE_USR'@'%';
SET PASSWORD FOR 'root'@'localhost' = PASSWORD('$root_pwd');
SQL
    kill "$pid"
    wait "$pid"
    trap - EXIT
    rm -f "$marker"
fi
exec mariadbd --user=mysql --skip-networking=0 --bind-address=0.0.0.0
