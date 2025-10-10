#!/bin/bash
# cleanup.sh - Clean up old Docker images

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source shared configuration and functions
source "${SCRIPT_DIR}/shared.sh"

# Check if LABEL parameter is provided
if [ -z "${LABEL}" ]; then
    echo "❌ LABEL is required."
    echo "Usage: LABEL=org.opencontainers.image.source=https://github.com/owner/repository ./cleanup.sh"
    exit 1
fi

# Prune Docker images with the specified label
docker image prune -a --force --filter "label=${LABEL}"

echo "✅ Cleaned up old images with label: ${LABEL}"
