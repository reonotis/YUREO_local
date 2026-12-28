#!/bin/sh
set -e

# Only when running as root (the container normally runs as www-data, which already owns the files).
if [ "$(id -u)" = "0" ] && [ -d storage ] && [ -d bootstrap/cache ]; then
    chown -R www-data:www-data storage bootstrap/cache
    chmod -R 775 storage bootstrap/cache
fi

exec "$@"
