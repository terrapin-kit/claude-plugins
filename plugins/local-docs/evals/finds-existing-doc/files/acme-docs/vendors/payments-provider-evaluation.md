# Payments provider evaluation

Draft, 2026-10-02.

## Decision

Go with **Northwind Pay** for card processing. Stay on the current ACH processor
until Northwind's ACH support is out of beta (expected Q2 2027).

## Why

- Northwind supports per-tenant merchant accounts; Contoso Payments does not.
- Fees: Northwind 2.6% + 20c, Contoso 2.4% + 30c. Equal at about $50; most Acme
  invoices are larger, so Contoso is slightly cheaper, but the tenant model decides it.

## Open

- Sign the DPA before go-live.
- Confirm chargeback webhooks in the sandbox.
