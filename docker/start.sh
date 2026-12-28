#!/bin/sh
set -e

cd /app

if [ -z "$APP_KEY" ]; then
    echo "[start] APP_KEY is not set. Add it in Vercel Project Settings > Environment Variables (php artisan key:generate --show)." >&2
fi

# The container filesystem is ephemeral: a SQLite database only lives as long
# as this instance. Set DB_CONNECTION/DB_URL to an external database for real data.
if [ "$DB_CONNECTION" = "sqlite" ]; then
    mkdir -p "$(dirname "$DB_DATABASE")"
    touch "$DB_DATABASE"
fi

php artisan optimize
php artisan migrate --force --no-interaction || echo "[start] Database migration failed; continuing so the app can report the error." >&2

exec frankenphp php-server --root /app/public --listen ":${PORT:-80}"
