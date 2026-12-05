# Proposed Payment Middleware (high-level; not implemented)

_Date: 2026-12-05 · Gateway-agnostic. **The specific gateway is not yet known.** No gateway SDK, API, or capability is assumed. Items marked
⟨GW⟩ must be filled from the gateway's official documentation._

## Purpose

An independently controlled backend that (1) is the **only** component trusted to decide that an order is paid, based on authenticated gateway
evidence, and (2) communicates that decision to the vend authority through a **supported** interface: the manufacturer open API (approach B),
a terminal (C), or our own controller service (F). It never bypasses manufacturer security or hardware safety controls.

## Context

```mermaid
flowchart LR
  subgraph Ours["Our middleware (trusted)"]
    API[Order API]
    SM[Order state machine]
    GA[Gateway adapter ⟨GW⟩]
    WH[Webhook receiver]
    REC[Reconciler]
    VA[Vend-authority adapter<br/>vendor open API / own controller]
    DB[(Append-only ledger + orders DB)]
    SEC[(Secret manager)]
    MON[Monitoring & alerting]
  end
  Machine[Machine / vendor cloud] -->|"authenticated: create order (product, machine)"| API
  API --> SM --> GA -->|initiate payment| GW[(Payment gateway)]
  GW -->|signed webhook| WH --> SM
  SM -->|server-side status query| GA
  SM -->|vend authorisation once| VA --> Machine
  Machine -->|vend result| VA --> SM
  REC <-->|settlement reports| GW
  REC --> DB
  SM --> DB
  GA -.secrets.-> SEC
  WH -.secrets.-> SEC
  SM --> MON
```

## Components

| Component | Responsibilities |
|---|---|
| **Gateway adapter** | One interface (`initiate`, `query_status`, `refund`, `verify_notification`, `fetch_settlement`), one implementation per gateway ⟨GW⟩. No gateway-specific logic leaks into the state machine |
| **Machine authentication** | Each machine (or the vendor cloud) authenticates with a per-machine credential: mTLS client certificate or signed requests with a key stored server-side and provisioned once. Rotation and revocation supported. A machine can create orders but **cannot** set payment state |
| **Server-side order validation** | Product, price, currency, and machine are looked up server-side from the catalog. Client-sent prices are ignored. Order amount is fixed at creation |
| **Payment initiation** | Creates the gateway payment with our order ID as merchant reference and idempotency key; stores the gateway reference; returns only display data (e.g. QR payload) |
| **Webhook processing** | Verify signature/HMAC/certificate per ⟨GW⟩, timestamp freshness, replay protection (store event IDs), amount/currency/reference match. **Then** confirm with a server-side status query before marking `Paid` |
| **Transaction status verification** | Polling fallback for missing webhooks; exponential back-off until expiry |
| **Idempotency** | Unique keys on order creation (client request ID), gateway initiation (order ID), webhook events (event ID), vend authorisation (order ID). At-most-once vend per order enforced by DB constraint |
| **Expiration** | Configurable TTL per order. On expiry, cancel or void at the gateway ⟨GW⟩; late payments after expiry go to automatic refund or a manual-review queue |
| **Vend authorisation** | Issued once, only from `Paid`, through the supported vend authority. Signed and bound to order ID, machine, and slot |
| **Uncertain delivery recovery** | If no vend result arrives before the timeout, the order moves to `DeliveryUncertain` and reconciliation uses controller telemetry and operator review. No automatic re-vend. Refund on confirmed failure |
| **Refunds** | Triggered by `VendFailed`, operator decision, or late payment. Idempotent refund requests; track partial refunds ⟨GW⟩ |
| **Reconciliation** | Daily: gateway settlement report ↔ ledger ↔ vend results. Discrepancy queue with alerts |
| **Network-interruption recovery** | Durable outbox for outbound calls (vend, refund); retries with idempotency; machine resumes by querying order status by ID after reconnect |
| **Ledger / audit** | Append-only event log of every state transition (who, what, when, evidence hash). No card data or secrets logged |
| **Secret management** | Gateway credentials and webhook keys in a managed secret store (KMS/Vault). Never in code, images, or the kiosk. Least-privilege service identities; rotation runbook |
| **Monitoring** | Metrics: payment conversion, webhook latency, verification failures, uncertain deliveries, refund rate, reconciliation mismatches. Alerts on signature failures and anomalies |

## Explicit non-goals

- No component accepts a client-asserted "paid" flag.
- No modification of the vendor APK, no simulation of vendor payment status, no direct motor commands outside a documented interface.
- Not designed until the gateway (B-07) and vend-authority interface (B-04/B-05) are documented.

## Open inputs required

Gateway: auth model, payment-initiation flow, notification signing, status query, refund, settlement report, sandbox, certification ⟨GW⟩.
Vend authority: manufacturer open API or controller interface (M2/M3).
