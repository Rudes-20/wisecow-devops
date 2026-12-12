#!/usr/bin/env bash

URL="${1:-http://localhost:4499}"
LOG_FILE="$HOME/app-health.log"

HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "$URL")
CURL_STATUS=$?

if [ "$CURL_STATUS" -eq 0 ] && [[ "$HTTP_CODE" == 2* ]]; then
    echo "$(date) - UP: $URL (HTTP $HTTP_CODE)" | tee -a "$LOG_FILE"
    exit 0
else
    echo "$(date) - DOWN: $URL (HTTP $HTTP_CODE)" | tee -a "$LOG_FILE"
    exit 1
fi
