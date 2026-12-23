#!/usr/bin/env bash
# Send a fake alert to the Shuffle webhook.
set -euo pipefail
URL="${1:?Usage: $0 <shuffle_webhook_url>}"
curl -sS -X POST -H 'Content-Type: application/json' \
  --data @"$(dirname "$0")/sample-alert.json" "$URL"
echo
