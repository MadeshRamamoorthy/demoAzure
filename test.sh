#!/usr/bin/env bash
# Hello-world call through Kong AI Gateway -> Azure AI Foundry.
# KONG_PROXY_URL is the public URL of the DP running in Azure (e.g. http://<lb-ip>:8000).

set -euo pipefail

: "${KONG_PROXY_URL:?set KONG_PROXY_URL to your Azure DP proxy endpoint}"

curl -sS -X POST "${KONG_PROXY_URL%/}/hello-ai" \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [
      {"role": "system", "content": "You are a concise assistant."},
      {"role": "user",   "content": "Say hello from Kong AI Gateway in one short sentence."}
    ]
  }' | jq .
