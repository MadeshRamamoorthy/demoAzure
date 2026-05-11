#!/usr/bin/env bash
# Hello-world call through Kong AI Gateway -> AWS Bedrock.
# KONG_PROXY_URL is the public URL of your DP (e.g. http://<lb-ip>:8000).

set -euo pipefail

: "${KONG_PROXY_URL:?set KONG_PROXY_URL to your DP proxy endpoint}"

curl -sS -X POST "${KONG_PROXY_URL%/}/hello-bedrock" \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [
      {"role": "system", "content": "You are a concise assistant."},
      {"role": "user",   "content": "Say hello from Kong AI Gateway via Bedrock in one short sentence."}
    ]
  }' | jq .
