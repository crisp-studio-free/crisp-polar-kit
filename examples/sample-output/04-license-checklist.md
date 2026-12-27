# License key migration checklist & rollback notes — Lemon Squeezy → Polar

Sources checked 2026-12-27: https://polar.sh/docs/migrate-lemon-squeezy

## 0 · Before you touch anything

- [ ] **Keep this LS export as the baseline** — This export: 4 product(s), 6 variant(s), 11 paid order(s), 6 non-expired subscription(s), 9 license key(s). Archive it — it is your reconciliation record.
- [ ] **Freeze catalog edits in Lemon Squeezy** — Do not rename products, change prices or delete variants while the migration is in progress. New sales are fine until you switch them.
- [ ] **Put the deadline on the calendar: 2027-03-31** — Lemon Squeezy stops processing transactions (including subscription renewals) on 2027-03-31. No extensions. Its own guide recommends starting no later than mid-January 2027 — a full migration can take up to 8 weeks.
- [ ] **Review the import plan (dry-run)** — 14 API step(s) for 6 product(s) and 4 license-key benefit(s). Run against the Polar sandbox first.
- [ ] **List every LS webhook endpoint you run** — 10 event(s) in this export's webhook list. Use the webhook diff report to rewrite each handler for Polar's payload shape.

## 1 · Import catalog, customers and benefits in Polar

- [ ] **Connect Lemon Squeezy in Polar: Settings → Migrations** — You need an LS API key with read access. Polar assesses what can move, then imports products, discounts and customers. Billing stays on Lemon Squeezy during import. Physical goods and some other categories are not supported — check the assessment screen.
- [ ] **Re-apply the license-key benefits: 4 variant(s) sell keys; the plan proposes activation limit 5 with self-serve deactivation on** — Polar turns LS license keys, files and links into Polar benefits: License key benefit with the same activation limit; File downloads benefit with files copied; Links as a custom benefit note.
- [ ] **Past one-time buyers get benefits as soon as benefits are set up** — Covers paid and partly refunded orders (11 paid in this export). Polar does not email them — they find everything in the customer portal.
- [ ] **Know which keys will not move 1:1** — Keys that are disabled or expired on LS get no Polar key. A customer who bought the same product more than once keeps one key; the other keys stay on LS only. Usage and validation counts start at zero. A key whose value already exists in your Polar organization gets a new key.
- [ ] **Activated devices stay activated** — 7 key(s) in this export have activations. Polar keeps each LS activation under the same ID, so your saved instance_id works as Polar's activation_id in validate and deactivate. Devices activated on LS after the key moved are not on Polar — activate them again once.
- [ ] **Unlimited-activation keys** — 1 key has no activation limit. On Polar these have no device limit: existing devices keep working but Polar will not activate new ones. Validate these keys without a device id.

## 2 · Ship the dual-check update in your app (before switching any subscription)

- [ ] **Check Polar first, then Lemon Squeezy only when Polar says "Not found"** — Polar 200 → valid. Polar 404 with "License key is no longer active." or "License key has expired." → invalid, do NOT ask Lemon Squeezy (after a Polar refund the key often still works there). Polar 404 with "Not found" → the key is not on Polar yet → ask your current LS check. Anything else or no answer → treat as an outage, not an invalid key.
- [ ] **Derive the 404 case from the detail field, not the status code alone** — Rejected details: "License key is no longer active." · "License key has expired.". Any other 404 detail means "not on Polar yet".
- [ ] **Point the app at your Polar organization id** — Validate endpoint: POST https://api.polar.sh/v1/customer-portal/license-keys/validate with { key, organization_id, activation_id?, conditions? }. Activate / deactivate use the same prefix. The kit's worker-template proxies these with your organization id and a 24 h cache.
- [ ] **Send activation_id (the old instance_id) on validate and deactivate** — Keys with an activation limit need the activation_id to validate a device. Skipping it makes the call fail for limited keys.
- [ ] **Test with a real migrated key in the Polar sandbox** — Run a sandbox purchase, confirm the key validates, reaches the activation limit, deactivates, and that refunded keys are rejected.

## 3 · Move new sales to Polar

- [ ] **Create Polar checkout links / products for every LS variant** — Products in the plan: Waveform Icons Pack — Single license · Waveform Icons Pack — Studio license · Tidewater Pro — Monthly · Tidewater Pro — Yearly · Tidewater Starter Kit — Starter Kit · Legacy Pack (2023) — Legacy
- [ ] **Swap every buy button, /checkout link and payment link on your site** — Search your site, README files, blog posts and email templates for lemonsqueezy.com/checkout links. The kit's worker /api/checkout wraps Polar checkout creation so links can be changed in one place.
- [ ] **Turn OFF Lemon Squeezy cancellation emails before switching subscriptions** — LS sees the switch as a cancellation and would email every switched customer. Turn that email off in the LS store email settings.
- [ ] **Keep LS webhooks running until the last subscription is switched** — LS sends subscription_cancelled and later subscription_expired for every subscription that switches. Make sure those handlers do not remove access or start churn emails for subscriptions that have moved to Polar.

## 4 · Copy saved cards from Lemon Squeezy

- [ ] **Request the card copy in Lemon Squeezy with Polar as the destination** — Step 6 of Polar's migration wizard walks you through it. LS copies customers and saved cards to Polar; it usually starts within a week.
- [ ] **Identify payment methods that cannot move** — PayPal, Cash App Pay, Link, and the recurring approval on India-issued cards do not carry over. Those subscriptions still switch; the first renewal on Polar fails unless Polar has another copied card, and the customer is asked to re-enter payment details. Ask these customers to update their payment method in the customer portal after the switch.

## 5 · Switch billing per subscription (irreversible)

- [ ] **Confirm the app update is live — switching cannot be undone** — Once a subscription switches, its license key lives on Polar. An app that only asks Lemon Squeezy can no longer rely on it.
- [ ] **Switch subscriptions one at a time (6 non-expired in this export)** — Statuses: active 2 · on_trial 1 · cancelled 1 · past_due 1 · paused 1 · expired 1. A subscription that renews within 24 hours stays on Lemon Squeezy so it is not charged twice — Polar marks it skipped; start the switch again after that renewal goes through. A subscription already cancelled on LS still switches and Polar ends it on the same date.
- [ ] **Tell customers what to expect** — Polar does not send a separate email about the switch. The first renewal reminder and first receipt from Polar include a short note that billing moved.
- [ ] **After each switch, verify one license validate and one webhook delivery** — Check the customer portal shows the key and the subscription, and that your Polar webhook endpoint receives subscription.migrated / benefit_grant.created.

## 6 · Decommission Lemon Squeezy

- [ ] **Remove the Lemon Squeezy fallback check once every subscription has switched** — Only after LS has stopped processing payments too. Until then, a 404 "Not found" from Polar must still fall back to LS.
- [ ] **Disable LS webhook endpoints** — After the last switch and after 2027-03-31. Keep the delivery log export if you need an audit trail.
- [ ] **Archive exports, keys and reconciliation notes** — Keep this LS export, the mapping table, apply-log.json and the diff report together with the date each subscription switched.

## Rollback notes

- Switching a subscription from Lemon Squeezy to Polar cannot be undone. Before any switch, the only rollback is to stop and re-plan.
- New sales stay reversible until 2027-03-31: point your buy buttons back to the Lemon Squeezy checkout links (keep them saved) and Polar refunds are processed on Polar's side.
- Catalog imports in Polar are reversible: archive or delete the imported products in Polar; Lemon Squeezy's catalog is not changed by the import.
- App dual-check is additive: if Polar has a problem, the fallback branch still asks Lemon Squeezy for keys Polar does not know — but once a key is on Polar, only Polar's answer counts.
- Saved-card copies cannot be moved back; they live on Polar after the copy.
- Keep the LS webhook endpoint enabled with the cancellation/expiration handlers muted until the last switch — a muted handler is easier to re-enable than a deleted endpoint.
- If a switched subscription later needs to move away from Polar, Polar's customer portal is the source of truth for its card and status; export Polar orders before cancelling.

