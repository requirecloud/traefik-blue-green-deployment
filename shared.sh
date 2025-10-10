#!/bin/bash
# shared.sh - Common variables and functions for blue-green deployment scripts

# Default environment variables
ENV="${ENV:-prod}"
PROJECT="${PROJECT:-blue-green-app}"
SSH_HOST="${SSH_HOST:-myserver}"
SSH_USER="${SSH_USER:-myuser}"
DOCKER_HOST=ssh://${SSH_USER}@${SSH_HOST}
TRAEFIK_DYNAMIC_CONF_PATH="${TRAEFIK_DYNAMIC_CONF_PATH:-/opt/traefik/dynamic}"
EXPECTED_STRING="${EXPECTED_STRING:-Blue/Green}"

# Load environment-specific variables
if [ -f ".env.${ENV}" ]; then
    set -a
    source ".env.${ENV}"
    set +a
fi

# Docker command with host
_docker="docker -H ${DOCKER_HOST}"

# Router name
_router_name="${PROJECT}@file"

# Function to get current active service
get_current_service() {
    curl -s "http://${SSH_HOST}/api/http/routers/${_router_name}" | jq -r '.service'
}

# Function to determine if current is blue or green
get_current() {
    local current_service="$1"
    if echo "${current_service}" | grep -q "${PROJECT}-blue"; then
        echo "blue"
    else
        echo "green"
    fi
}

# Function to get next deployment target
get_next() {
    local current_service="$1"
    if echo "${current_service}" | grep -q "${PROJECT}-blue"; then
        echo "green"
    else
        echo "blue"
    fi
}

# Function to get current image
get_current_image() {
    local current_service="$1"
    local service_name="${current_service%@file}"
    ${_docker} inspect "${service_name}" -f '{{json .Config.Image}}' 2>/dev/null
}

# Function to extract build number from image
get_build_from_image() {
    local image="$1"
    echo "${image}" | sed -n 's/.*:build-\([0-9]*\).*/\1/p'
}

# Function to get blue build number
get_blue_build() {
    local current_service="$1"
    local current_build="$2"
    if echo "${current_service}" | grep -q "${PROJECT}-blue"; then
        echo "${current_build}"
    else
        echo "${BUILD}"
    fi
}

# Function to get green build number
get_green_build() {
    local current_service="$1"
    local current_build="$2"
    if echo "${current_service}" | grep -q "${PROJECT}-blue"; then
        echo "${BUILD}"
    else
        echo "${current_build}"
    fi
}

# Initialize computed variables
_current_service=$(get_current_service)
_current=$(get_current "${_current_service}")
_current_image=$(get_current_image "${_current_service}")
_current_build=$(get_build_from_image "${_current_image}")
_next=$(get_next "${_current_service}")
_blue_build=$(get_blue_build "${_current_service}" "${_current_build}")
_green_build=$(get_green_build "${_current_service}" "${_current_build}")

# Export variables that may be needed by other scripts
export ENV PROJECT SSH_HOST SSH_USER TRAEFIK_DYNAMIC_CONF_PATH EXPECTED_STRING
export _docker _router_name _current_service _current _current_image _current_build _next _blue_build _green_build
