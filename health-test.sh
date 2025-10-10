#!/bin/bash
# health-test.sh - Test health of the deployed service

set -e
#set -o xtrace

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source shared configuration and functions
source "${SCRIPT_DIR}/shared.sh"

# Health check parameters with defaults
MAX_ATTEMPTS="${MAX_ATTEMPTS:-10}"
SLEEP_INTERVAL="${SLEEP_INTERVAL:-3}"
URL="${URL:-http://localhost:8080}"

# Perform health checks with retries
for i in $(seq 1 ${MAX_ATTEMPTS}); do
    echo "Attempt ${i}/${MAX_ATTEMPTS} on ${_next}"
    
    # Execute curl inside the container
    RESULT=$(${_docker} exec "${PROJECT}-${_next}" curl -s -w "\n%{http_code}" "${URL}" 2>/dev/null) || {
        sleep ${SLEEP_INTERVAL}
        continue
    }
    
    # Extract status code (last line) and body (all but last line)
    STATUS=$(echo "${RESULT}" | tail -n 1)
    BODY=$(echo "${RESULT}" | sed '$d')
    
    # Check if status is 200
    if [ "${STATUS}" -eq 200 ]; then
        # Check if body contains expected string
        if echo "${BODY}" | grep -q "${EXPECTED_STRING}"; then
            echo "✅ All good"
            exit 0
        else
            echo "❌ Response did not contain: ${EXPECTED_STRING}"
            exit 1
        fi
    fi
    
    # If this was the last attempt, report failure
    if [ ${i} -eq ${MAX_ATTEMPTS} ]; then
        echo "❌ did not get HTTP 200 after ${MAX_ATTEMPTS} attempts, got: ${STATUS}"
        exit 1
    fi
    
    sleep ${SLEEP_INTERVAL}
done

echo "❌ could not connect after ${MAX_ATTEMPTS} attempts, got: ${STATUS}"
exit 1
