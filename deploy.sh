#!/bin/bash
# deploy.sh - Deploy the next blue/green service

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source shared configuration and functions
source "${SCRIPT_DIR}/shared.sh"

# Deploy the next service using docker compose
BUILD_BLUE="${_blue_build}" BUILD_GREEN="${_green_build}" \
docker compose up "app-${_next}" --wait

echo "✅ Deployed app-${_next}"
