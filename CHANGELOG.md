# Changelog

## 1.0.0 — 2026-12-27

First public release.

- **Cloudflare Workers + Polar.sh starter (`worker-template/`)** — Web Crypto only
  - `GET /health`
  - `GET|POST /api/checkout` — Polar checkout session wrapper (`POST /v1/checkouts`) with static checkout-link fallback (email / discount / metadata prefill)
  - `POST /api/webhooks/polar` — Standard Webhooks signature verification (HMAC-SHA256 over `webhook-id.timestamp.body`, ±300 s, legacy Polar secret accepted), KV idempotency by `webhook-id`, event dispatch for order.refund, subscription lifecycle, benefit grants and `customer.state_changed`
  - `POST /api/license/activate|validate|deactivate` — license proxy with server-side `organization_id`, CORS allow-list, 24 h KV cache (`Cache-Control: public, max-age=86400`), 60 s negative cache, 502/429 mapping
  - `POST /api/download/token` + `GET /api/download` — HMAC-signed 15-minute download token, file-key allow-list, streamed R2 response
  - `GET|POST /api/portal` — Polar customer session redirect
  - `simulate-webhook.mjs` — local in-process simulator and remote sender (`--local`, `--url`, `--replay`, `--bad-signature`)
  - 24 unit tests
- **Migration CLI (`bin/ls-to-polar.mjs`, Node 18+ ESM, zero dependencies)** — Lemon Squeezy export folders or single JSON/CSV files → `01-product-mapping.md`, `02-polar-import-plan.json` (dry-run default; `--apply --yes` with `POLAR_ACCESS_TOKEN`, `--live` for production), `03-webhook-diff.md|.json`, `04-license-checklist.md`, `audit.json`
- **Local stdio MCP server (`mcp/server.mjs`, MCP 2025-06-18, zero dependencies)** — tools: `audit_ls_export` (Free), `plan_polar_migration`, `diff_webhook_events`, `generate_worker_config` (Pro); `--status`, `--activate`, `--deactivate`; Polar license keys (`CPKM-…`, 5 activations per key, 24 h revalidation, 7-day offline grace)
- **Offline interactive demo (`demo/index.html`)** — single file, no external requests: fee comparison (Lemon Squeezy vs Polar Starter / Pro / Growth / Scale / Early Member; international card, subscription, PayPal, monthly volume), webhook event diff viewer with payload samples, migration checklist with progress saved locally
- **Sample Lemon Squeezy export (`examples/ls-sample-export/`)** — fictional store with 4 products / 6 variants, 14 orders, 7 subscriptions, 9 license keys, webhook list
- **Fee reference** checked 2026-12-27 against Polar's fee page and Lemon Squeezy's pricing / fee docs
- **Standalone verifier** (`node verify.mjs`)
