#!/bin/bash

# Send READY to supervisor
printf "READY\n"

while read line; do
    # Read the header line
    echo "Received event: $line" >&2
    
    # Extract content length using sed
    content_length=$(echo "$line" | sed -n 's/.*len:\([0-9]*\).*/\1/p')
    
    if [ -n "$content_length" ] && [ "$content_length" -gt 0 ]; then
        # Read the payload
        payload=$(head -c "$content_length")
        echo "Payload: $payload" >&2
        
        # Extract process name from payload using sed
        processname=$(echo "$payload" | sed -n 's/.*processname:\([^ ]*\).*/\1/p')
        echo "Process name: $processname" >&2
        
        if [ "$processname" = "postfix" ]; then
            echo "Postfix exited, shutting down container..." >&2
            # Send result first
            printf "RESULT 2\nOK"
            # Signal PID 1 (tini) to shutdown the container
            kill -TERM 1
            exit 0
        fi
    fi
    
    # Send result back to supervisor
    printf "RESULT 2\nOK"
    printf "READY\n"
done
