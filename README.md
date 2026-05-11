# Kong AI Gateway + AWS Bedrock - Hello World

Minimal example that proxies a chat completion through **Kong AI Gateway** to
**AWS Bedrock**.

- **Control Plane:** Kong Konnect (SaaS)
- **Data Plane:** Kong Gateway (Azure or AWS — Bedrock is called over the public
  AWS endpoint, so the DP just needs egress to `bedrock-runtime.<region>.amazonaws.com`)
- **LLM:** Any Bedrock model your account has access to (Claude, Llama, Titan, Mistral, …)

```
client  ──HTTP──▶  Kong DP  ──ai-proxy (SigV4)──▶  AWS Bedrock
                     ▲
                     │ config sync
                Konnect CP (SaaS)
```

## Prerequisites

1. A Konnect Control Plane with a Kong DP attached (port `8000` reachable).
2. Bedrock **model access granted** for the model id you set in `.env`
   (AWS console → Bedrock → *Model access*).
3. An IAM principal with `bedrock:InvokeModel` on that model. Two options:
   - **Static keys** (simplest for a hello world): put them in `.env` and they
     flow into the plugin config.
   - **IAM role on the DP host/pod**: leave the `aws_access_key_id` /
     `aws_secret_access_key` fields empty in `kong.yaml`; the plugin picks up
     creds from the standard AWS provider chain.
4. Local tools: [`deck`](https://docs.konghq.com/deck/) ≥ 1.43, `curl`, `jq`.

## Configure

```bash
cp .env.example .env
# fill in Konnect PAT, AWS creds, region, and Bedrock model id
set -a; . ./.env; set +a
```

## Sync config to Konnect

```bash
deck gateway sync kong.yaml \
  --konnect-token "$KONNECT_PAT" \
  --konnect-control-plane-name "$KONNECT_CP_NAME"
```

## Test

```bash
./test.sh
```

Expected output: an OpenAI-shaped chat completion. Kong normalizes Bedrock's
native response (Converse API) into the `llm/v1/chat` schema, so the same
client payload works across providers.

## What the `ai-proxy` plugin does here

- `route_type: llm/v1/chat` — accepts an OpenAI-style chat payload.
- `model.provider: bedrock` — Kong signs the request with **SigV4** and
  forwards it to `https://bedrock-runtime.<region>.amazonaws.com/model/<id>/converse`.
- `options.bedrock.aws_region` + creds — selects the regional endpoint and
  authenticates. Leave creds blank to use the DP's IAM role.

## Switching models

Just change `DECK_BEDROCK_MODEL` and re-sync. Examples:

| Model id                                          | Family    |
| ------------------------------------------------- | --------- |
| `anthropic.claude-3-5-sonnet-20240620-v1:0`       | Anthropic |
| `anthropic.claude-3-haiku-20240307-v1:0`          | Anthropic |
| `meta.llama3-1-70b-instruct-v1:0`                 | Meta      |
| `mistral.mistral-large-2407-v1:0`                 | Mistral   |
| `amazon.titan-text-premier-v1:0`                  | Amazon    |

## Next things to try

- Combine this with the Azure branch using **`ai-proxy-advanced`** to
  load-balance or fail over between Bedrock and Azure AI Foundry.
- Add **`ai-rate-limiting-advanced`** for per-consumer token budgets.
- Add **`ai-semantic-cache`** to cut Bedrock spend on repeated prompts.
- Add **`ai-prompt-guard`** to block disallowed prompt patterns.
