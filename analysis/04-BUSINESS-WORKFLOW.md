# 04 — Vending Business Workflow

_Date: 2026-12-05 · Scope: high-level behaviour only. No machine-control commands were examined or invoked._

## Evidence constraint

The business logic is **not statically observable**. It is either in the encrypted payload or, more likely, in the remote web application shown
in `IndexActivity`'s WebView. Fewer than 20 app-specific strings exist, and none concerns products, prices, orders, payment, or dispensing.
This document therefore describes the **most likely** workflow for a WebView-shell cloud vending client and labels each step honestly.

## Most likely runtime workflow

```mermaid
sequenceDiagram
  autonumber
  participant OS as Android OS
  participant Shell as Native shell (packed)
  participant Web as WebView UI (remote)
  participant Cloud as Manufacturer cloud
  participant Pay as Payment provider
  participant Ctl as Machine controller
  OS->>Shell: BOOT_COMPLETED → BootBroadcastReceiver (CONFIRMED decl.)
  Shell->>Shell: LoadingActivity, permissions, version check (INFERRED)
  Shell->>Cloud: check for update / download APK (INFERRED)
  Shell->>Cloud: SocketService opens persistent channel (INFERRED)
  Shell->>Web: IndexActivity loads web UI (CONFIRMED WebView; URL UNKNOWN)
  Web->>Cloud: fetch catalog, prices, stock (INFERRED)
  Note over Web: Customer selects product(s) (INFERRED)
  Web->>Cloud: create order (INFERRED)
  Cloud->>Pay: create payment / QR (INFERRED)
  Web-->>Web: show payment QR / instructions (INFERRED)
  Pay-->>Cloud: payment notification (INFERRED)
  Cloud-->>Shell: vend instruction via socket (INFERRED)
  Shell->>Ctl: dispense (link UNKNOWN)
  Ctl-->>Shell: result (UNKNOWN)
  Shell-->>Cloud: delivery report (UNKNOWN)
```

## Feature status

See `04-FEATURE-INVENTORY.md` for the per-feature table. Summary:

| Area | Status |
|---|---|
| Boot auto-start, splash, permission prompts, background-service keep-alive, self-update, QR scanning, WebView UI | CONFIRMED (declarations/layouts/strings) |
| Remote management channel, cloud-hosted catalog/pricing/orders, QR-code payment | INFERRED |
| Cart, inventory sync, cancellation, refunds, delivery confirmation, failure handling, offline mode, restart recovery, admin screens | UNKNOWN |

## Offline / network recovery / restart (assessment)

- **Restart recovery:** the app restarts after reboot (CONFIRMED receiver) and keeps its service alive after task removal (`stopWithTask=false`,
  CONFIRMED). Whether an **in-flight transaction** survives a restart is UNKNOWN.
- **Offline:** if the UI is remote (A4), sales are probably **impossible offline** (INFERRED). No local catalog assets exist.
- **Network recovery:** the background-permission string says the app wants the "device connection" stable while backgrounded or locked (CONFIRMED text),
  which implies reconnect logic in `SocketService` (INFERRED).

## Administrative / remote management

- No native admin screens exist (only 3 functional activities + update dialog). Administration is **INFERRED** to be in the manufacturer
  cloud back office and/or hidden web routes. `ScanQrcodeActivity` may be used for **device binding** (scanning a machine/operator QR). That is a
  common pattern but UNKNOWN here.
- `helpBtn` (hidden by default) on the main screen suggests a service/help entry point that is toggled at runtime (INFERRED, low).

## What would resolve the unknowns

1. Manufacturer operator/integration documentation (preferred).
2. Operator back-office access (read-only) to see configurable payment methods.
3. An **authorised**, controlled observation of a test machine (which URL the WebView loads, which domains it contacts). This requires your explicit approval
   and is not part of this session (see `architecture/INTEGRATION_BLOCKERS.md`).
