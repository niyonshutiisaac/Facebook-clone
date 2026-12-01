#!/bin/sh
set -eu

cd /var/www/html

# Render generates a random 256-bit secret; Laravel expects base64-prefixed keys.
if [ -n "${APP_KEY:-}" ] && [ "${APP_KEY#base64:}" = "${APP_KEY}" ]; then
  export APP_KEY="base64:${APP_KEY}"
fi

mkdir -p storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs storage/app/public bootstrap/cache
chown -R www-data:www-data storage bootstrap/cache
[ -L public/storage ] || php artisan storage:link

# Wait for the private MySQL service, then apply schema migrations on each release.
attempt=1
until php artisan migrate --force; do
  if [ "$attempt" -ge 30 ]; then
    echo "Database migrations did not succeed after 30 attempts." >&2
    exit 1
  fi
  echo "MySQL is not ready; retrying migration ($attempt/30)..."
  attempt=$((attempt + 1))
  sleep 5
done

exec "$@"
