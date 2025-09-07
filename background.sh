#!/bin/bash

# Trap SIGTERM und SIGINT (docker stop sendet SIGTERM)
trap 'echo "Background script received SIGTERM, exiting..."; exit 0' SIGTERM SIGINT

while true; do
    echo "Background script active!"
    sleep 5
done

