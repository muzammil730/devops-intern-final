#!/usr/bin/env bash
set -euo pipefail

URL="${1:-http://localhost:8080}"

echo "Checking application health: $URL"

if ! HTTP_STATUS=$(curl -sS -o /dev/null -w "%{http_code}" --max-time 10 "$URL"); then
    echo "FAIL: Unable to connect to $URL" >&2
    exit 1
fi

if [[ "$HTTP_STATUS" == "200" ]]; then
    echo "PASS: HTTP 200 OK"
    exit 0
else
    echo "FAIL: Expected HTTP 200, received $HTTP_STATUS" >&2
    exit 1
fi
