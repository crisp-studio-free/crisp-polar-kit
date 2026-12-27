# Crisp Polar Kit / Migrator

**Cloudflare Workers + Polar.sh storefront starter, a Lemon Squeezy → Polar migration CLI, and a local MCP server for Claude Code, Cursor and Claude Desktop.**

Lemon Squeezy stops processing payments (including subscription renewals) on **March 31, 2027**. This kit is the working parts of moving off it: the Cloudflare Worker that fronts Polar (checkout, signed webhooks, a cached license proxy, signed downloads, the customer portal), a zero-dependency CLI that reads a Lemon Squeezy export and writes a migration plan, and an offline demo with a fee calculator.

Version 1.0.0 · CS Crisp Studio

[![Crisp Polar Kit — Workers + Polar starter, LS → Polar migration CLI, local MCP server](assets/card.png)](https://crisp-studio-hub.pages.dev/crisp-polar-kit/demo/)

- **Pro — US$49 one-time, lifetime, up to 5 devices:** https://buy.polar.sh/polar_cl_F3TX2pNsQR92Cz4YcOzUECv0KfR5c3MgWz43y1BpfrH
- **Live demo (fee calculator, webhook diff viewer, checklist):** https://crisp-studio-hub.pages.dev/crisp-polar-kit/demo/
- **Product page (store):** https://crisp-studio-hub.pages.dev/p/crisp-polar-kit/
- **Official MCP Registry:** `io.github.crisp-studio-free/crisp-polar-kit` (metadata listing — the MCP server ships in the Pro package)
- **Support:** a27685608@gmail.com

![Crisp Polar Kit offline demo — fee calculator and hero](assets/demo-desktop.png)

## This repository is the public showcase

| Path | What it is |
| --- | --- |
| `assets/card.png` · `assets/demo-desktop.png` | Product card (1200×675) and offline demo screenshot (1440×900) |
| `docs/fee-comparison.md` | Polar and Lemon Squeezy fee tables, worked examples and caveats (checked 2026-12-27) |
| `examples/sample-output/` | Real output of the v1.0.0 CLI on the bundled fictional export (Tidewater Tools): product mapping, Polar import plan JSON, webhook diff (MD + JSON), 29-item checklist, `audit.json` |
| `examples/claude-code-mcp-add.sh` · `cursor-mcp.json` · `claude_desktop_config.json` · `vscode-mcp.json` | MCP client configs for the local server |
| `server.json` | Official MCP Registry metadata |
| `LICENSE` · `CHANGELOG.md` | License terms and release notes |

**Not in this repository:** the Cloudflare Workers template (`worker-template/`), the migration CLI (`bin/ls-to-polar.mjs`), the shared library (`lib/`), the MCP server (`mcp/server.mjs`), the offline demo HTML (`demo/index.html`) and the release ZIP (`crisp-polar-kit-1.0.0.zip`, 37 files, 114,088 bytes) are **not** published here. They ship in the US$49 Pro package that Polar delivers after checkout.

## What the kit does

| Part | What it is |
| --- | --- |
| **Cloudflare Workers + Polar starter** (`worker-template/`) | Web Crypto only, zero runtime dependencies. Checkout wrapper, Standard Webhooks receiver with 30-day KV idempotency, license activation/validation proxy with a 24 h cache, 15-minute signed R2 download gate, customer portal redirect, webhook simulator and 24 tests |
| **Migration CLI** (`bin/ls-to-polar.mjs`) | Node 18+ ESM, zero dependencies. Lemon Squeezy export folder or single JSON/CSV file → product mapping, dry-run Polar import plan, webhook diff, license checklist, audit |
| **Local MCP server** (`mcp/server.mjs`) | MCP 2025-06-18 over stdio, zero dependencies. Four tools for Claude Code, Cursor, Claude Desktop and VS Code |
| **Offline demo** (`demo/index.html`) | One HTML file, zero external requests: fee calculator, webhook diff viewer, checklist with local progress |

### Worker routes (9)

| Method | Path | What it does |
| --- | --- | --- |
| GET | `/health` | Liveness and which bindings are configured (never prints secrets) |
| GET / POST | `/api/checkout` | Creates a Polar checkout session (`POST /v1/checkouts`) with `customer_email`, `discount_code` and `metadata[k]` prefill; falls back to the static checkout link when no access token is set |
| POST | `/api/webhooks/polar` | Verifies the Standard Webhooks signature (HMAC-SHA256 over `webhook-id.timestamp.body`, ±300 s; also accepts the pre-2026-09-08 Polar secret), deduplicates on `webhook-id` in KV for 30 days, applies the event and returns 202 |
| POST | `/api/license/activate` | Proxies Polar's `license-keys/activate` with the worker's own `organization_id` |
| POST | `/api/license/validate` | Proxies `license-keys/validate`, caches a 200 for 24 h in KV (`X-License-Cache: MISS/HIT`), negative-caches a 404 for 60 s |
| POST | `/api/license/deactivate` | Proxies `license-keys/deactivate` (needs `activation_id`) |
| POST | `/api/download/token` | Validates the license with Polar and returns a signed 15-minute token for one file key |
| GET | `/api/download?token=…` | Verifies the HMAC token and the file-key allow-list, streams the object from the R2 `DOWNLOADS` bucket as an attachment |
| GET / POST | `/api/portal` | Validates the key, opens a Polar customer session and redirects to the portal |

Webhook events applied: `order.paid`, `order.refunded` (revokes only on a full refund), `refund.updated`, the subscription lifecycle (`created`, `active`, `updated`, `cycled`, `uncanceled`, `resumed`, `canceled`, `paused`, `past_due`, `revoked`, `migrated`), `benefit_grant.*` and `customer.state_changed`. Unknown types are acknowledged with 202 and ignored.

### CLI outputs

`node bin/ls-to-polar.mjs <export> --out ./out`

| File | Contents |
| --- | --- |
| `01-product-mapping.md` | Lemon Squeezy product / variant / price / billing → Polar product, price and recurring interval |
| `02-polar-import-plan.json` | Ordered Polar REST steps (`POST /v1/products`, `POST /v1/benefits`, attach) with `dependsOn` references, API version `2026-10` |
| `03-webhook-diff.md` · `.json` | Every Lemon Squeezy event in the export → Polar event(s), change type, field-level path mapping, subscription status map, Polar-only events |
| `04-license-checklist.md` | 7-phase checklist with numbers from your export, plus rollback notes |
| `audit.json` | Counts, revenue, product summary, findings and a readiness score |

**Dry-run is the default.** Executing the plan needs all three: `--apply --yes` with `POLAR_ACCESS_TOKEN` in the environment, and `--live` for production. The token is never written to any artifact.

### MCP tools

| Tool | Tier | What it returns |
| --- | --- | --- |
| `audit_ls_export` | Free | Counts, revenue, products, findings, readiness score |
| `plan_polar_migration` | Pro | Dry-run plan: mapping + Polar API steps |
| `diff_webhook_events` | Pro | Event map + field-level diff |
| `generate_worker_config` | Pro | `wrangler.toml`, `.dev.vars.example` and deploy commands from your org and product IDs |

License keys look like `CPKM-…` (one-time purchase, 5 devices per key, self-serve deactivation in the Polar customer portal). The server checks the key with Polar's public license-key API (`activate` → `validate`), caches the result for 24 hours and keeps working offline for 7 days. That check is the only network request the product makes.

## Sample export → outputs (Tidewater Tools — fictional store)

Every name and key in the sample is made up. These numbers are what the v1.0.0 CLI prints on it; the full output is in [`examples/sample-output/`](examples/sample-output/).

| Metric | Result |
| --- | --- |
| Products / variants | 4 / 6 — Waveform Icons Pack (Single $29, Studio $79), Tidewater Pro (Monthly $12, Yearly $99), Tidewater Starter Kit ($19, no keys), Legacy Pack 2023 ($15, unpublished) |
| Orders | 14 — 11 paid, 1 refunded, 2 pending/failed ($571 paid, $29 refunded) |
| Subscriptions | 7 — 6 switchable (active 2, on_trial 1, cancelled 1, past_due 1, paused 1, expired 1) |
| License keys | 9 — 5 activated, 2 inactive, 1 disabled, 1 expired; 7 keys already have devices activated; 1 unlimited key |
| Webhook events in the export | 10 |
| Audit readiness | 70/100 · 0 blockers · 2 warnings (1 past_due subscription, 1 unlimited-activation key) |
| Polar import plan | 14 API steps → 6 products, 4 license benefits (dry run) |
| Webhook diff | 10 events mapped · 4 split · 3 renamed · 0 without equivalent · 10 payload fields marked *verify in sandbox* |
| License checklist | 7 phases · 29 items · 7 rollback notes |

Examples of the webhook changes the diff reports:

| Lemon Squeezy event | Polar event(s) | Change |
| --- | --- | --- |
| `order_created` | `order.created` · `order.updated` · `order.paid` | split — fulfil on `order.paid` only |
| `subscription_created` | `subscription.created` · `subscription.active` | split — grant access on `subscription.active` |
| `subscription_expired` | `subscription.revoked` · `subscription.updated` | renamed — revoke on `subscription.revoked` |
| `subscription_payment_failed` | `subscription.past_due` · `subscription.updated` | renamed — start dunning on `subscription.past_due` |
| `license_key_created` | `benefit_grant.created` · `customer.state_changed` | split |
| `license_key_updated` | `benefit_grant.updated` · `benefit_grant.revoked` | renamed |

## Fee reference — checked 2026-12-27

Polar — https://polar.sh/docs/merchant-of-record/fees

| Plan | Monthly | Per transaction | Break-even vs Starter (Polar's approx.) |
| --- | --- | --- | --- |
| Starter | Free | 5% + 50¢ | — |
| Pro | $20/mo | 3.8% + 40¢ | ~$1,379/mo in sales |
| Growth | $100/mo | 3.6% + 35¢ | ~$5,634/mo |
| Scale | $400/mo | 3.4% + 30¢ | ~$19,048/mo |
| Early Member (organization created before 2026-05-27) | Free | 4% + 40¢ + 0.5% on subscriptions | — |

- +1.5% on cards issued outside the US (including cards saved in Link); other payment methods do not incur it.
- Fees are calculated on the tax-inclusive total. Refunded transactions do not return the original fee. Disputes cost $15.

Lemon Squeezy — https://www.lemonsqueezy.com/pricing · https://docs.lemonsqueezy.com/help/getting-started/fees

- 5% + 50¢ per transaction, no monthly fee; +1.5% international, +1.5% PayPal, +0.5% subscription payments.
- Closed to new sign-ups 2026-11-16; stops processing payments 2027-03-31 (https://docs.lemonsqueezy.com/migration).

A **$49 one-time sale on a US card** costs $2.95 on Lemon Squeezy and $2.95 on Polar Starter — the same. Polar Pro is $2.26 (+$20/mo), Early Member $2.36. Subscriptions are 0.5% cheaper on Polar Starter; international cards are +1.5% on both. Full tables, worked examples and what the model leaves out: [`docs/fee-comparison.md`](docs/fee-comparison.md).

## Verified on the 1.0.0 build

- **Node tests 66/66** — worker 24 (signature, replay, refund, subscription lifecycle, checkout, license proxy, download gate, portal, simulator) · fees 8 · export loader 6 · plan/diff/checklist/worker-config 8 · CLI 7 · license 9 (against a mock Polar server) · MCP 4 (against a spawned stdio server).
- **`node verify.mjs` from the unzipped release passes 96 checks**, and the worker tests pass again from the unzipped copy (24/24).
- The offline demo passes **52 Playwright checks** with **0 external requests** and 0 console errors.
- Secret scan on the 37 release files: 0 findings.
- Release ZIP: 114,088 bytes, 37 files; SHA-256 `8f10c925302ba720be209a64525033fd050cd0735d1c44650cda4e3b9527ceaf` (the file attached to the Polar product).

**What is not verified yet:**

- **0 paid sales** at the time of this release. A real purchase → `CPKM-…` key → `--activate` round trip has not been tested end to end (activation and the four tools are covered against a mock Polar server; the live checkout page was checked showing a $49 one-time total).
- A real deployment to a Cloudflare account, and `wrangler dev` against live Polar, have not been run — the worker is tested in Node with in-memory KV/R2 doubles.
- `--apply` has run against a mock Polar API only, not against live Polar.
- 10 webhook payload fields are marked **verify in sandbox** in the diff report and need one sandbox delivery to confirm.

## License

See [LICENSE](LICENSE). One Polar license key (`CPKM-…`, 5 devices, unlimited lifetime, self-serve deactivation) covers the CLI, the MCP server and the worker template; the `audit_ls_export` MCP tool is free to use. The Pro files may not be redistributed.

---

© 2026 CS Crisp Studio · https://crisp-studio-hub.pages.dev/ · a27685608@gmail.com
