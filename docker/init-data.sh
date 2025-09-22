#!/bin/bash
set -e

echo "Starting database initialization..."

# Load environment variables from postgres.env if available
if [ -f "/docker-entrypoint-initdb.d/../.envs/postgres.env" ]; then
    echo "Loading environment variables from postgres.env..."
    source /docker-entrypoint-initdb.d/../.envs/postgres.env
fi

# Set defaults if not provided
POSTGRES_USER=${POSTGRES_USER:-root}
POSTGRES_DB=${POSTGRES_DB:-n8n}
POSTGRES_NON_ROOT_USER=${POSTGRES_NON_ROOT_USER:-n8n}
POSTGRES_NON_ROOT_PASSWORD=${POSTGRES_NON_ROOT_PASSWORD:-n8n}

echo "Creating n8n user and setting up database permissions..."

# Create the n8n user and database if they don't exist
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
    DO \$\$
    BEGIN
        -- Check if user exists
        IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = '$POSTGRES_NON_ROOT_USER') THEN
            CREATE USER $POSTGRES_NON_ROOT_USER WITH PASSWORD '$POSTGRES_NON_ROOT_PASSWORD';
            RAISE NOTICE 'User $POSTGRES_NON_ROOT_USER created successfully';
        ELSE
            RAISE NOTICE 'User $POSTGRES_NON_ROOT_USER already exists';
        END IF;
    END
    \$\$;

    -- Grant privileges
    GRANT ALL PRIVILEGES ON DATABASE $POSTGRES_DB TO $POSTGRES_NON_ROOT_USER;
    GRANT ALL ON SCHEMA public TO $POSTGRES_NON_ROOT_USER;
    GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO $POSTGRES_NON_ROOT_USER;
    GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO $POSTGRES_NON_ROOT_USER;

    -- Grant default privileges for future objects
    ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO $POSTGRES_NON_ROOT_USER;
    ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO $POSTGRES_NON_ROOT_USER;
EOSQL

echo "Database initialization completed successfully."
echo "User: $POSTGRES_NON_ROOT_USER"
echo "Database: $POSTGRES_DB"