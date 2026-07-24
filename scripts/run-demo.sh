#!/usr/bin/env bash
# Fires a fresh Sentry-shaped incident at the deployed app and drives the FULL pipeline:
# patch -> sandbox -> evals -> PR on demo-buggy-app -> phone call to the on-call engineer.
# Unique incident id per run, so it can be re-run endlessly without collisions.
#
# Usage: bash scripts/run-demo.sh [app-url]
set -euo pipefail
URL="${1:-https://voicesre-app.onrender.com}"
ID="DEMO-$(date +%s)"

echo "Dispatching incident $ID to $URL ..."
echo "Watch the dashboard: $URL"
echo "Your phone will ring from (202) 852-8388 when the pipeline finishes (~60-90s)."
echo

curl -sS -X POST "$URL/api/webhooks/sentry" \
  -H "Content-Type: application/json" \
  -d '{
    "data": { "issue": { "id": "'"$ID"'", "title": "TypeError: Cannot read properties of null (reading '"'"'property'"'"')", "metadata": { "value": "null deref in triggerTypeError" } } },
    "event": {
      "environment": "production",
      "entries": [
        { "type": "exception", "data": { "values": [ { "stacktrace": { "frames": [ { "filename": "lib/buggy.ts", "lineNo": 7 } ] } } ] } }
      ]
    }
  }'
echo
echo "Pipeline finished — answer the phone and talk to VoiceSRE."
