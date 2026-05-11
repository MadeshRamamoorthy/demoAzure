# Kong AI Gateway + Azure AI Foundry - Hello World

Minimal example that proxies a chat completion through **Kong AI Gateway** to
**Azure AI Foundry**.

- **Control Plane:** Kong Konnect (SaaS)
- **Data Plane:** Kong Gateway running in Azure (AKS / VM / Container Apps)
- **LLM:** Azure AI Foundry deployment (e.g. `gpt-4o-mini`)

```
client  ──HTTP──▶  Kong DP (Azure)  ──ai-proxy──▶  Azure AI Foundry
                       ▲
                       │ config sync
                  Konnect CP (SaaS)
```

## Prerequisites

1. A Konnect account with a Control Plane created.
2. A Kong DP node running in Azure and attached to that CP. Quickest path:
   `Konnect UI → Gateway Manager → New Data Plane Node → Linux/Docker/Kubernetes`
   then run the generated command on an Azure VM / AKS pod. Expose port `8000`.
3. An Azure AI Foundry resource with a chat-model deployment, plus its API key.
4. Local tools: [`deck`](https://docs.konghq.com/deck/) ≥ 1.43, `curl`, `jq`.

## Configure

```bash
cp .env.example .env
# edit .env with your Konnect PAT, Azure key, Foundry instance + deployment names
set -a; . ./.env; set +a
```

## Sync config to Konnect

```bash
deck gateway sync kong.yaml \
  --konnect-token "$KONNECT_PAT" \
  --konnect-control-plane-name "$KONNECT_CP_NAME"
```

Konnect propagates the config to your Azure DP within seconds.

## Test

```bash
./test.sh
```

Expected output:

```json
{
  "id": "chatcmpl-...",
  "object": "chat.completion",
  "choices": [
    { "message": { "role": "assistant", "content": "Hello from Kong AI Gateway!" } }
  ],
  ...
}
```

## What the `ai-proxy` plugin does here

- `route_type: llm/v1/chat` — accepts an OpenAI-style chat payload.
- `model.provider: azure` — Kong rewrites the request to
  `https://{azure_instance}.openai.azure.com/openai/deployments/{deployment}/chat/completions?api-version=...`
- `auth.header_name: api-key` — Azure's auth header, value injected from env.

## Next things to try

- Add `ai-prompt-template` to enforce a system prompt.
- Add `ai-rate-limiting-advanced` for token-based limits.
- Add `ai-prompt-guard` / `ai-semantic-cache` to test guardrails and caching.
- Add a second provider (OpenAI, Bedrock) and use `ai-proxy-advanced` for
  load-balancing / failover between Azure and another model.
