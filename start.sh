#!/bin/sh
# Restores the scores database, then serves the app while replicating changes.
set -e
export DB_PATH="${DB_PATH:-/tmp/db.sqlite3}"
SERVER="daphne -b 0.0.0.0 -p ${PORT:-8080} webapps.asgi:application"

if [ -n "$REPLICA_URL" ]; then
  litestream restore -if-db-not-exists -if-replica-exists -o "$DB_PATH" "$REPLICA_URL"
  python manage.py migrate --noinput
  exec litestream replicate -exec "$SERVER" "$DB_PATH" "$REPLICA_URL"
fi

python manage.py migrate --noinput
exec $SERVER
