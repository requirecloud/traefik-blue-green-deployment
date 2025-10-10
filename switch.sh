#!/bin/bash
# switch.sh - Switch Traefik router to the next service

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source shared configuration and functions
source "${SCRIPT_DIR}/shared.sh"

# Create a temporary file for the updated configuration
TEMP_FILE=$(mktemp)

# Update the router configuration to point to the next service
yq ".http.routers.${PROJECT}.service = \"${PROJECT}-${_next}@file\"" \
   "config/traefik/${PROJECT}.yaml" > "${TEMP_FILE}"

if [ $? -ne 0 ]; then
    rm -f "${TEMP_FILE}"
    echo "❌ Invalid Yaml syntax"
    exit 1
fi

# Copy the updated configuration to the remote host
yq e '.' "${TEMP_FILE}" | ssh "${SSH_USER}@${SSH_HOST}" \
   "cat > ${TRAEFIK_DYNAMIC_CONF_PATH}/${PROJECT}.yaml"

RESULT=$?
rm -f "${TEMP_FILE}"

if [ ${RESULT} -ne 0 ]; then
    echo "❌ Invalid Yaml syntax"
    exit 1
fi

echo "✅ ${_next} is now active"
