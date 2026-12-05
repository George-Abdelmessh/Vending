# 04 — Order Lifecycle

_The vendor app's actual order state machine is **UNKNOWN** (packed code, likely server-side). This document contains (1) what is known,
(2) a **reference lifecycle** that any payment integration must satisfy, and (3) the questions the manufacturer must answer. The reference is a
requirements model, not a description of the vendor's implementation._

## 1. Known facts

| Fact | Class |
|---|---|
| UI for ordering runs in a WebView | CONFIRMED |
| No local order DB/schema visible | CONFIRMED (absence in visible artifacts) |
| A persistent socket channel exists that could deliver vend commands | INFERRED |
| Where order state is authoritative (cloud vs device) | UNKNOWN (INFERRED: cloud) |

## 2. Reference lifecycle (integration requirement, not vendor behaviour)

```mermaid
stateDiagram-v2
  [*] --> Created: customer selects product (price fixed server-side)
  Created --> PaymentPending: payment initiated with gateway
  PaymentPending --> Paid: authenticated gateway evidence verified server-side
  PaymentPending --> Expired: timeout
  PaymentPending --> Cancelled: customer/operator cancel
  PaymentPending --> Failed: gateway declined
  Paid --> VendRequested: vend authorised by server (once, idempotent)
  VendRequested --> Delivered: controller confirms drop
  VendRequested --> VendFailed: controller reports failure
  VendRequested --> DeliveryUncertain: no confirmation before timeout / power or network loss
  VendFailed --> RefundPending
  DeliveryUncertain --> Reconciling: operator/telemetry review
  Reconciling --> Delivered
  Reconciling --> RefundPending
  RefundPending --> Refunded: gateway confirms refund
  Delivered --> [*]
  Refunded --> [*]
  Expired --> [*]
  Cancelled --> [*]
  Failed --> [*]
```

Invariants:
1. **Price and product are fixed server-side at `Created`.** The client cannot change them.
2. `Paid` is reached **only** from verified gateway evidence (authenticated webhook + server-side status query), never from a client flag.
3. Exactly **one** `VendRequested` per `Paid` order (idempotency key = order ID).
4. `DeliveryUncertain` is a first-class state. It is never silently treated as delivered or failed.
5. Every transition is logged append-only with timestamps and source.

## 3. Questions for the manufacturer (blocking)

| # | Question |
|---|---|
| Q1 | Where is the order state authoritative: cloud, app, or controller? |
| Q2 | How is a vend authorised: cloud→socket→app→controller, or cloud→controller directly? Is the command signed? |
| Q3 | Does the controller report per-slot drop confirmation (e.g. drop sensor)? |
| Q4 | What happens to a paid order if the app restarts or loses network mid-vend? |
| Q5 | Is there a documented API for an **external payment system** to mark an order paid / request a vend (server-to-server)? |
| Q6 | What refund hooks exist (automatic on vend failure)? |
| Q7 | Payment timeout/expiry values and cancellation semantics. |
