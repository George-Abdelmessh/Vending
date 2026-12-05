# Proposed Trust Model

## Actors and trust levels

| Actor | Trust | Can assert | Cannot assert |
|---|---|---|---|
| Customer device | Untrusted | Intent to buy | Anything about payment state |
| Kiosk app (vendor, packed) | **Untrusted for money** (unauditable, physically exposed, SEC-02) | Product selection; display; vend result telemetry (as evidence, not truth) | Payment success |
| Manufacturer cloud | Trusted for vend execution per contract; opaque | Vend result, machine status | Payment success *for our gateway* (unless it obtained it from us) |
| Our middleware | Trusted (we operate it) | Payment success, **only** from gateway evidence | Physical delivery (needs controller evidence) |
| Payment gateway | Authoritative for money | Payment, refund, settlement | Delivery |
| Machine controller | Authoritative for physical dispense | Drop/vend result | Payment |

## Rules

1. **R1 Money truth:** `Paid` requires (a) a webhook whose authenticity is verified per gateway docs, **and** (b) a matching server-side status query
   (amount, currency, merchant reference, status). Either alone is insufficient (a without b risks replay or misconfiguration; b without a is acceptable only
   for polling recovery and must still match all fields).
2. **R2 Single vend:** a vend authorisation is issued at most once per order, bound to `{order_id, machine_id, slot, amount, expiry}` and signed or delivered over an
   authenticated channel.
3. **R3 Fixed price:** the amount is computed server-side at order creation and is immutable.
4. **R4 Uncertain delivery** is resolved by evidence and human review, never by optimistic retry.
5. **R5 Least authority:** machine credentials can create and read their own orders only.
6. **R6 Secrets** never leave the backend's secret store; the kiosk holds no gateway secrets.
7. **R7 No bypass:** the design depends on the manufacturer's vend authority or a documented controller interface. It never circumvents manufacturer authentication,
   signing, or hardware safety interlocks.
8. **R8 Auditability:** every decision references the evidence that justified it (webhook ID, query response hash, vend result ID).

## Threats addressed

| Threat | Control |
|---|---|
| Forged/replayed webhook | Signature verification, event-ID dedupe, timestamp window, status-query confirmation (R1) |
| Client claims payment | Kiosk cannot set state (R5); SEC-07 class issues neutralised |
| Price tampering in UI/MITM (SEC-01/03) | Server-side price (R3); amount match in R1 |
| Double vend on retry | Idempotent single authorisation (R2) |
| Network loss mid-transaction | Durable outbox, status resumption, `DeliveryUncertain` state (R4) |
| Secret leakage from kiosk (SEC-06) | No secrets on kiosk (R6) |
| Insider/ops error | Append-only ledger, reconciliation, alerts (R8) |
