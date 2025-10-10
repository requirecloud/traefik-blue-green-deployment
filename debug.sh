#!/bin/bash
# debug.sh - Display debug information about blue-green deployment state

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source shared configuration and functions
source "${SCRIPT_DIR}/shared.sh"

# Fetch service information from Traefik API
SERVICE_BLUE=$(curl -s "http://${SSH_HOST}/api/http/services/${PROJECT}-blue@file" | jq -r '.name')
SERVICE_GREEN=$(curl -s "http://${SSH_HOST}/api/http/services/${PROJECT}-green@file" | jq -r '.name')

# Display debug information with colored output
echo -e "🔀 Router: \033[1;36m${_router_name}\033[0m (if null, then router does not yet exist)"
echo -e "🔵 Blue service: \033[1;36m${SERVICE_BLUE}\033[0m (if null, then service does not yet exist)"
echo -e "🟢 Green service: \033[1;36m${SERVICE_GREEN}\033[0m (if null, then service does not yet exist)"
echo "----------"

# Display current service information
if [ "${_current}" = "blue" ]; then
    CURRENT_EMOJI="🔵"
else
    CURRENT_EMOJI="🟢"
fi
echo -e "CURRENT: \033[1;36m${_current}\033[0m ${CURRENT_EMOJI}"
echo -e "-Service: \033[1;36m${_current_service}\033[0m (if null, then service does not yet exist)"
echo -e "-Image: \033[1;36m${_current_image}\033[0m"
echo -e "-Build: \033[1;36m${_current_build}\033[0m"
echo "----------"

# Display next service information
if [ "${_next}" = "blue" ]; then
    NEXT_EMOJI="🔵"
else
    NEXT_EMOJI="🟢"
fi
echo -e "NEXT: \033[1;36m${_next}\033[0m ${NEXT_EMOJI}"
echo -e "-Service: \033[1;36m${PROJECT}-${_next}@file\033[0m"
echo "----------"

# Display Docker Compose environment variables
echo "Envs for Docker Compose:"
echo -e "-BUILD_BLUE: \033[1;36m${_blue_build}\033[0m for blue container"
echo -e "-BUILD_GREEN: \033[1;36m${_green_build}\033[0m for green container"
