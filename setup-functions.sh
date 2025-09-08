#!/bin/bash

# Utility functions for nginx setup
# Source this file in your entrypoint.sh: source /usr/local/bin/setup-functions.sh

# Wait for a service to be available
wait_for_service() {
    local host=$1
    local port=$2
    local timeout=${3:-30}
    local count=0

    echo "Waiting for $host:$port to be available..."
    while ! nc -z "$host" "$port" 2>/dev/null; do
        if [ $count -ge $timeout ]; then
            echo "ERROR: $host:$port not available after ${timeout}s"
            exit 1
        fi
        sleep 1
        count=$((count + 1))
    done
    echo "$host:$port is available!"
}
