# Fee comparison — Lemon Squeezy vs Polar (checked 2026-12-27)

Figures below were read from the official pages on **2026-12-27** and are the only
numbers the kit's fee calculator uses. Re-check the linked pages before relying on them.

Sources:

- Polar fees — https://polar.sh/docs/merchant-of-record/fees
- Lemon Squeezy pricing — https://www.lemonsqueezy.com/pricing
- Lemon Squeezy fees — https://docs.lemonsqueezy.com/help/getting-started/fees
- Lemon Squeezy migration notice — https://docs.lemonsqueezy.com/migration

## Polar plans

| Plan | Monthly | Per transaction | Break-even vs Starter (Polar's approx., monthly sales) |
| --- | --- | --- | --- |
| Starter | Free | 5% + 50¢ | — |
| Pro | $20/mo | 3.8% + 40¢ | ~$1,379/mo |
| Growth | $100/mo | 3.6% + 35¢ | ~$5,634/mo |
| Scale | $400/mo | 3.4% + 30¢ | ~$19,048/mo |
| Early Member (organization created before 2026-05-27) | Free | 4% + 40¢ + 0.5% on subscriptions | — |

- Polar adds **+1.5%** on cards issued outside the US (including cards saved in Link). Other payment methods do not incur it.
- Fees are calculated on the total the customer pays, **tax included**.
- Refunded transactions do not return the original fee. Disputes cost $15.

## Lemon Squeezy

- 5% + 50¢ per transaction, no monthly fee.
- +1.5% international card, +1.5% PayPal, +0.5% subscription payments.
- Closed to new sign-ups on 2026-11-16; stops processing payments (including subscription renewals) on **2027-03-31**.

## Worked examples (same formulas as the kit's calculator)

Each component is rounded to cents before adding up, the way Polar's own example adds up.

| Case | Lemon Squeezy | Polar Starter (free) | Polar Pro ($20/mo) | Polar Early Member |
| --- | --- | --- | --- | --- |
| $49 one-time, US card | $2.95 | $2.95 (same) | $2.26 (−$0.69 + $20/mo) | $2.36 (−$0.59) |
| $49, card issued outside the US | $3.69 | $3.69 (same) | $3.00 | $3.10 |
| $49 subscription, card issued outside the US | $3.94 | $3.69 (−$0.25) | $3.00 | $3.35 |
| $49 subscription, US card | $3.20 | $2.95 (−$0.25) | $2.26 | $2.36 |

Two official examples the calculator reproduces exactly:

- **Polar, $37.50 card issued in Sweden** — Starter 5% + 50¢ = $2.38, +1.5% international = $0.56 → $2.94 (Pro $2.39, Growth $2.26, Scale $2.14).
- **Lemon Squeezy, $24 card issued in France** — 5% + 50¢ = $1.70, +1.5% international = $0.36 → $2.06.

So for a US-card one-time sale the platform fee is the same on Lemon Squeezy and
Polar Starter. Subscriptions are 0.5% cheaper on Polar Starter. International cards
cost +1.5% on both.

## What the model leaves out (recheck official pages)

- Payout / withdrawal fees (both pass on processor payout fees; they depend on bank country and currency)
- Currency conversion and FX spread
- VAT / sales tax amounts themselves (both rates apply to the tax-inclusive total)
- Dispute fees ($15 per dispute on Polar), affiliate and marketing add-ons
- Tax rates, which differ by buyer country

The kit does not model any of these — the interactive demo in the ZIP shows the same
"recheck official pages" note next to the comparison.
