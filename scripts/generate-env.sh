#!/bin/bash

# Script to generate a .env file with a random API secret

# Get the directory where the script is located and go to parent directory
PARENT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$PARENT_DIR/.env"

# Check if .env or .env.north file already exists
if [[ -f "$ENV_FILE" || -f "$ENV_FILE.north" ]]; then
    echo "Warning: $ENV_FILE or $ENV_FILE.north already exists."
    read -p "Do you want to overwrite them? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Aborted. Either $ENV_FILE nor $ENV_FILE.north were not modified."
        exit 0
    fi
fi

# ask several parameters for nomad-hzb setup
read -p "please type in your variants identifier (e.g. 'battery-data-space'): " VARIANT
read -p "path to volumes folder (e.g. '/nfs/qumulo-a/nomadXX/.nomad_hzb_bat_storage_nomadXX/.volumes'): " VOLUMES_FOLDER
read -p "proxy host (e.g. proxy.what.ever.org): " PROXY_HOST
read -p "proxy port (e.g. 1234): " PROXY_PORT
read -p "how many workers your oasis should have? " WORKER_REPLICA_COUNT
read -p "how many memory should a worker have (e.g. 3G)? " WORKER_MAX_MEMORY
read -p "how many cpu cores a worker should have (e.g. 2.0)? " WORKER_MAX_CPU_COUNT
read -p "host name (e.g. localhost): " NOMAD_HOSTNAME
read -p "maintainer e-mail: " NOMAD_META_MAINTAINER_EMAIL
NOMAD_HOSTNAME="${NOMAD_HOSTNAME//https\:\/\//}"
NOMAD_HOSTNAME="${NOMAD_HOSTNAME//http\:\/\//}"

# Generate a random 64-character API secret using openssl
HUB_SERVICE_API_TOKEN=$(openssl rand -hex 32)

# Create the .env file and check for errors
if ! cat > "$ENV_FILE" << EOF

VARIANT='$VARIANT'
DOCKER_COMPOSE_MONGO_VOLUME='$VOLUMES_FOLDER/mongo'
DOCKER_COMPOSE_FS_VOLUME='$VOLUMES_FOLDER/fs'
PROXY_HOST='$PROXY_HOST'
PROXY_PORT='$PROXY_PORT'
WORKER_REPLICA_COUNT='$WORKER_REPLICA_COUNT'
WORKER_MAX_MEMORY='$WORKER_MAX_MEMORY'
WORKER_MAX_CPU_COUNT='$WORKER_MAX_CPU_COUNT'

NOMAD_SERVICES_API_SECRET='$(openssl rand -hex 32)'
# API token for nomad services to communicate with the hub, can be generated with: openssl rand -hex 32
NOMAD_NORTH_HUB_SERVICE_API_TOKEN='$HUB_SERVICE_API_TOKEN'
NOMAD_FS_NORTH_HOME_EXTERNAL='$VOLUMES_FOLDER/fs/north/users'
NOMAD_FS_PUBLIC_EXTERNAL='$VOLUMES_FOLDER/fs/public'
NOMAD_FS_STAGING_EXTERNAL='$VOLUMES_FOLDER/fs/staging'
NOMAD_HOSTNAME='$NOMAD_HOSTNAME'
NOMAD_META_DEPLOYMENT='oasis'
NOMAD_META_DEPLOYMENT_URL='https://${NOMAD_HOSTNAME}'
NOMAD_META_MAINTAINER_EMAIL='$NOMAD_META_MAINTAINER_EMAIL'

EOF
then
    echo "Error: Failed to write to $ENV_FILE" >&2
    echo "Please check write permissions for the directory: $PARENT_DIR" >&2
    exit 1
fi


# Create the .env file and check for errors
if ! cat > "$ENV_FILE.north" << EOF
# OAuth2 settings for authentication with Keycloak
KEYCLOAK_URL="https://nomad-lab.eu/fairdi/keycloak/auth"
KEYCLOAK_REALM="fairdi_nomad_prod"
OAUTH_CLIENT_ID="nomad_public"
OAUTH_CLIENT_SECRET=""

# API key for nomad services to communicate with the hub, can be generated with: openssl rand -hex 32
SERVICE_API_TOKEN='$HUB_SERVICE_API_TOKEN'

# Key for encryption of user_settings, can be generated with: openssl rand -hex 32
JUPYTERHUB_CRYPT_KEY='$(openssl rand -hex 32)'
EOF
then
    echo "Error: Failed to write to $ENV_FILE.north" >&2
    echo "Please check write permissions for the directory: $PARENT_DIR" >&2
    exit 1
fi


echo "✓ $ENV_FILE and $ENV_FILE.north files are created successfully!"
echo "✓ Generated a 64-character API token and encryption keys."
echo ""
echo "You can now run 'docker compose up -d' to start NOMAD Oasis."
