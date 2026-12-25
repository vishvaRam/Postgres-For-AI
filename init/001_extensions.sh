#!/bin/sh
set -e

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" -v db="$POSTGRES_DB" <<-EOSQL
    -- 1. Ensure public schema exists and has correct permissions
    CREATE SCHEMA IF NOT EXISTS public;
    GRANT USAGE ON SCHEMA public TO public;

    -- 2. Explicitly install pgvector into the public schema (for LightRAG)
    CREATE EXTENSION IF NOT EXISTS vector SCHEMA public;

    -- 3. Update search path dynamically for the chosen database
    ALTER DATABASE :"db" SET search_path = ag_catalog, public, "\$user";

    -- 4. Enable other extensions
    CREATE EXTENSION IF NOT EXISTS age;
    CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
    CREATE EXTENSION IF NOT EXISTS pg_cron;
    CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
    CREATE EXTENSION IF NOT EXISTS pg_trgm;
EOSQL