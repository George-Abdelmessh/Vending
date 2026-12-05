# Recommended Integration Approach

_Date: 2026-12-05_

## Recommendation (conditional)

**Pursue a supported, server-side integration (A → B) with the manufacturer first, and run C/F discovery in parallel as fallback.
Do not pursue APK modification (G).**

Reasoning, from evidence:
1. The APK is a packed WebView shell (CONFIRMED). Its payment orchestration and vend authorisation are most likely in the manufacturer cloud
   (INFERRED, medium). **The decision point for "paid → vend" is therefore probably not in the APK**, and changing the APK would not move it.
2. The APK exposes no integration surface (CONFIRMED). A companion app cannot attach without vendor support.
3. Modifying the APK is blocked by packing and signing, would be overwritten by vendor OTA, and could not be audited for financial integrity.

The claim that integration is possible is **not yet supported**: it depends on answers from the manufacturer.

## Target architecture (if approach B is confirmed)

```mermaid
flowchart LR
  Kiosk["Kiosk (vendor app, unchanged)"] <--> VCloud["Manufacturer cloud"]
  VCloud <-- "documented, authenticated open API<br/>(order paid / vend result / refund)" --> MW["Our payment middleware"]
  MW <-- "gateway API + signed webhooks" --> GW["Local payment gateway"]
  Customer["Customer phone"] --> GW
```

The vendor app is unchanged, and the vendor cloud keeps vend authority. Our middleware supplies **verified** payment evidence through a supported API.
See `PROPOSED_PAYMENT_MIDDLEWARE.md` and `PROPOSED_TRUST_MODEL.md`.

## Decision path

```mermaid
flowchart TD
  S[Ask manufacturer: M1, M2] --> Q1{Gateway supported natively?}
  Q1 -- yes --> A[Approach A: configure; validate reconciliation]
  Q1 -- no --> Q2{External-payment / open API exists?}
  Q2 -- yes --> B[Approach B: build middleware]
  Q2 -- no --> Q3{Controller supports external cashless device?}
  Q3 -- yes --> C[Approach C: certified terminal]
  Q3 -- no --> Q4{Controller protocol documented & licensable?}
  Q4 -- yes --> F[Approach F: replacement app + own cloud]
  Q4 -- no --> E{Vendor offers source / custom build?}
  E -- yes --> E1[Approach E]
  E -- no --> X[Re-evaluate hardware/vendor choice]
```

## Immediate next actions (no code)

1. Send the manufacturer the questions in `analysis/05-MANUFACTURER-DEPENDENCIES.md` (M1–M10) and `analysis/04-ORDER-LIFECYCLE.md` (Q1–Q7).
2. Obtain read-only access to the operator back office and inventory its payment settings.
3. Obtain the local gateway's official documentation (see APK_DISCOVERY_REPORT §12).
4. Optional and non-invasive: photograph the controller board and wiring with the machine powered off (see `analysis/05-HARDWARE-ARCHITECTURE.md`).
5. Optional, **only with your explicit approval in a later session**: a controlled observation on a test (non-production) machine to identify which
   domains the WebView and socket contact (destinations only; no interception of payment data, no TLS bypass).
