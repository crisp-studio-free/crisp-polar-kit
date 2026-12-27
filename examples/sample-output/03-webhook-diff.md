# Webhook event diff — Lemon Squeezy → Polar

Sources checked 2026-12-27: https://polar.sh/docs/integrate/webhooks/events

LS events in this export's webhook list: `order_created`, `order_refunded`, `subscription_created`, `subscription_updated`, `subscription_cancelled`, `subscription_expired`, `subscription_payment_success`, `subscription_payment_failed`, `license_key_created`, `license_key_updated`

| LS event | Polar event(s) | Change | Action | Verify |
| --- | --- | --- | --- | --- |
| `order_created` | `order.created` `order.updated` `order.paid` | split | Fulfil on `order.paid` only (order.created / order.updated can be pending). | 1 field(s) |
| `order_refunded` | `order.refunded` `refund.created` `refund.updated` | direct | Revoke entitlement on `order.refunded`; use refund.* only for accounting. | 1 field(s) |
| `subscription_created` | `subscription.created` `subscription.active` | split | Grant access on `subscription.active` (subscription.created can still be incomplete). |  |
| `subscription_updated` | `subscription.updated` | direct | Treat as the catch-all: re-read status, period end and cancel_at_period_end. | 2 field(s) |
| `subscription_cancelled` | `subscription.canceled` `subscription.updated` | direct | Keep access until current_period_end; revoke on `subscription.revoked`. | 1 field(s) |
| `subscription_expired` | `subscription.revoked` `subscription.updated` | renamed | Revoke access on `subscription.revoked` (also fires when payment retries are exhausted). | 1 field(s) |
| `subscription_payment_success` | `order.paid` `subscription.cycled` `order.updated` | split | Record renewals from `order.paid` where billing_reason is subscription_cycle, or from subscription.cycled. |  |
| `subscription_payment_failed` | `subscription.past_due` `subscription.updated` | renamed | Start dunning messaging on `subscription.past_due`. |  |
| `license_key_created` | `benefit_grant.created` `customer.state_changed` | split | Listen to `benefit_grant.created` (license_keys benefit) and/or `customer.state_changed`. | 3 field(s) |
| `license_key_updated` | `benefit_grant.updated` `benefit_grant.revoked` | renamed | Sync key state (granted / disabled / revoked) on benefit_grant.updated and benefit_grant.revoked. | 1 field(s) |

## order_created → order.created, order.updated, order.paid

Polar sends order.created (pending), then order.updated and order.paid once payment settles. Use order.paid for delivery, license provisioning and emails.

| Lemon Squeezy path | Polar path | Change | Note | Check |
| --- | --- | --- | --- | --- |
| `meta.event_name` | `type` | renamed |  | documented |
| `data.id` | `data.id` | renamed | LS numeric id → Polar UUID. Store the Polar order id; keep the LS id in metadata if you need to reconcile. | documented |
| `data.attributes.user_email` | `data.customer.email` | moved |  | documented |
| `data.attributes.total` | `data.total_amount` | renamed | Both integer cents. | documented |
| `data.attributes.subtotal` | `data.subtotal_amount` | renamed |  | documented |
| `data.attributes.tax` | `data.tax_amount` | renamed |  | documented |
| `data.attributes.currency` | `data.currency` | same |  | documented |
| `data.attributes.status` | `data.status` | same | LS 'paid' → Polar 'paid'. Polar adds 'partially_refunded'. | documented |
| `data.attributes.first_order_item.product_id` | `data.product_id` | renamed | LS int → Polar UUID. Map via your product mapping table. | documented |
| `data.attributes.first_order_item.variant_id` | `data.product_id` | removed | Polar has no variant on the order; each Polar price is its own price row. | documented |
| `meta.custom_data` | `data.metadata` | moved | LS custom_data (checkout custom data) → Polar order metadata you set on the checkout session. | documented |
| `data.attributes.created_at` | `data.created_at` | same |  | documented |
| `data.attributes.refunded` | `data.refunded_amount` | derived | LS boolean → Polar amount in cents. | verify in sandbox |
| `—` | `data.billing_reason` | added | purchase \| subscription_create \| subscription_cycle \| subscription_update \| subscription_meter_cycle. | documented |

## order_refunded → order.refunded, refund.created, refund.updated

Polar sends order.refunded for full and partial refunds, plus refund.created / refund.updated. Original transaction fees are not returned on either platform.

| Lemon Squeezy path | Polar path | Change | Note | Check |
| --- | --- | --- | --- | --- |
| `data.attributes.refunded` | `data.refunded_amount` | derived |  | verify in sandbox |
| `data.attributes.status` | `data.status` | renamed | Polar: 'refunded' or 'partially_refunded'. | documented |
| `data.attributes.user_email` | `data.customer.email` | moved |  | documented |
| `data.attributes.total` | `data.total_amount` | renamed |  | documented |

## subscription_created → subscription.created, subscription.active

Polar subscription.created fires before the first payment is confirmed; subscription.active follows once paid.

| Lemon Squeezy path | Polar path | Change | Note | Check |
| --- | --- | --- | --- | --- |
| `data.attributes.status` | `data.status` | renamed |  | documented |
| `data.attributes.user_email` | `data.customer.email` | moved |  | documented |
| `data.attributes.product_id` | `data.product_id` | renamed |  | documented |
| `data.attributes.variant_id` | `data.product_id` | removed | Polar subscriptions point at a product, not a variant. | documented |
| `data.attributes.renews_at` | `data.current_period_end` | renamed |  | documented |
| `data.attributes.created_at` | `data.started_at` | renamed |  | documented |
| `meta.custom_data` | `data.metadata` | moved |  | documented |

## subscription_updated → subscription.updated

Polar sends subscription.updated alongside every specific subscription.* event.

| Lemon Squeezy path | Polar path | Change | Note | Check |
| --- | --- | --- | --- | --- |
| `data.attributes.status` | `data.status` | renamed |  | documented |
| `data.attributes.cancelled` | `data.cancel_at_period_end` | derived | LS cancelled boolean → Polar cancel_at_period_end boolean. | documented |
| `data.attributes.renews_at` | `data.current_period_end` | renamed |  | documented |
| `data.attributes.ends_at` | `data.ends_at` | same |  | verify in sandbox |
| `data.attributes.pause` | `data.status === "paused"` | derived |  | verify in sandbox |

## subscription_cancelled → subscription.canceled, subscription.updated

Polar: default cancellation keeps access until the end of the period.

| Lemon Squeezy path | Polar path | Change | Note | Check |
| --- | --- | --- | --- | --- |
| `data.attributes.status` | `data.status` | renamed | LS 'cancelled' (two l) → Polar 'canceled' (one l). | documented |
| `data.attributes.ends_at` | `data.ends_at` | same |  | verify in sandbox |
| `data.attributes.cancelled` | `data.cancel_at_period_end` | derived |  | documented |

## subscription_expired → subscription.revoked, subscription.updated

| Lemon Squeezy path | Polar path | Change | Note | Check |
| --- | --- | --- | --- | --- |
| `data.attributes.status` | `data.status` | renamed | LS 'expired' → Polar 'revoked' event; subscription status becomes 'canceled' or 'unpaid'. | documented |
| `data.attributes.ends_at` | `data.ended_at` | renamed |  | verify in sandbox |

## subscription_payment_success → order.paid, subscription.cycled, order.updated

Polar renewal sequence: subscription.cycled → subscription.updated → order.created → order.updated → order.paid.

| Lemon Squeezy path | Polar path | Change | Note | Check |
| --- | --- | --- | --- | --- |
| `data.attributes.total` | `data.total_amount` | renamed |  | documented |
| `data.attributes.status` | `data.status` | renamed |  | documented |
| `—` | `data.billing_reason` | added |  | documented |

## subscription_payment_failed → subscription.past_due, subscription.updated

| Lemon Squeezy path | Polar path | Change | Note | Check |
| --- | --- | --- | --- | --- |
| `data.attributes.status` | `data.status` | renamed | Polar 'past_due'. | documented |

## license_key_created → benefit_grant.created, customer.state_changed

Polar delivers a license key as a benefit grant of type license_keys. The key value is read from the customer state (granted_benefits[].properties) or the customer portal — confirm the exact properties shape in your sandbox.

| Lemon Squeezy path | Polar path | Change | Note | Check |
| --- | --- | --- | --- | --- |
| `data.attributes.key` | `data.properties.license_key.key` | moved | Key value is not guaranteed in the webhook; fetch customer state by customer_id if properties only carry ids. | verify in sandbox |
| `data.attributes.status` | `data.is_granted / data.is_revoked` | derived |  | documented |
| `data.attributes.activation_limit` | `benefit.properties.activations.limit` | moved | Activation limit is configured on the Polar benefit, not per key. | verify in sandbox |
| `data.attributes.user_email` | `data.customer.email` | moved |  | documented |
| `data.attributes.order_id` | `data.order_id` | renamed |  | verify in sandbox |

## license_key_updated → benefit_grant.updated, benefit_grant.revoked

A key that is disabled or revoked no longer validates. Rotating a key fires benefit_grant.updated.

| Lemon Squeezy path | Polar path | Change | Note | Check |
| --- | --- | --- | --- | --- |
| `data.attributes.status` | `data.is_granted / data.properties` | derived |  | verify in sandbox |
| `data.attributes.activations_count` | `—` | removed | Read activation state from the Polar license-key API instead. | documented |

## Subscription status map

| Lemon Squeezy | Polar |
| --- | --- |
| `on_trial` | `trialing` |
| `active` | `active` |
| `paused` | `paused` |
| `past_due` | `past_due` |
| `unpaid` | `unpaid` |
| `cancelled` | `canceled` |
| `expired` | `canceled (event: subscription.revoked)` |

## Polar-only events worth subscribing to

- `customer.state_changed` — One payload with active subscriptions, granted benefits and meter balances — often enough for access control.
- `benefit_grant.created / revoked` — Licence key and file grants, e.g. from the Lemon Squeezy migration benefit setup.
- `refund.created / refund.updated` — Refund lifecycle in addition to order.refunded.
- `subscription.cycled` — Fires at the start of every new billing period, before the renewal payment is attempted.
- `subscription.migrated` — Sent when Polar takes over a subscription migrated from Lemon Squeezy.
- `checkout.created / updated / expired` — Abandoned checkout recovery.
