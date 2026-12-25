#!/bin/sh
set -e

# Match the official postgres image default: POSTGRES_DB -> POSTGRES_USER -> postgres
TARGET_DB="${POSTGRES_DB:-${POSTGRES_USER:-postgres}}"

# If no custom command is passed (or it's just "postgres" flags), inject our defaults
if [ "$#" -eq 0 ] || [ "$1" = "postgres" ]; then
    shift 2>/dev/null || true
    set -- postgres \
        -c shared_preload_libraries='pg_cron,pg_stat_statements' \
        -c cron.database_name="${TARGET_DB}" \
        "$@"
fi

exec /usr/local/bin/docker-entrypoint.sh "$@"