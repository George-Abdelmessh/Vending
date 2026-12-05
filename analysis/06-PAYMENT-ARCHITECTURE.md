# 06 — Existing Payment Architecture

_Business/component level only. No authentication schemes, endpoints, or signing material were extracted. None is visible in any case: the code is packed._

## Determinations

| Question | Answer | Class | Evidence | Confidence |
|---|---|---|---|---|
| Supported payment methods | **Unknown.** Most likely QR-code mobile payment (WeChat Pay and possibly Alipay) shown in the web UI | INFERRED | WebView UI; `WXPayEntryActivity`; Chinese-market vendor; no terminal/NFC/MDB evidence | Low–Medium |
| Provider categories | Mobile wallet (WeChat Pay INFERRED). Cards, cash, and terminals: no evidence | INFERRED / UNKNOWN | as above | Low |
| Third-party payment SDKs in APK | WeChat OpenSDK **INFERRED** from the callback activity name only. No Alipay/UnionPay/Stripe markers visible | INFERRED | manifest | Low (payload hides SDK code) |
| Payment managed locally or remotely | **Remotely (cloud)**, most likely | INFERRED | Remote web UI; no local payment UI; persistent cloud socket | Medium |
| Representation of payment status | UNKNOWN (web UI and/or socket messages) | UNKNOWN | — | — |
| Configurable providers | UNKNOWN. If cloud-side, configuration would be in the operator back office | UNKNOWN | — | — |
| Documented payment extension interface | **None observed** in APK | CONFIRMED absence (APK surface) | No exported services, providers, or intent APIs | High (for APK) |
| External terminal supported | No evidence | UNKNOWN | — | — |
| Independent companion app feasible | **Not via any observable interface** | CONFIRMED absence of IPC surface | 03-COMPONENT-INVENTORY | High |
| Manufacturer backend mandatory | **Very likely yes**: UI and management appear cloud-hosted | INFERRED | A4, A7 | Medium |

## Notable signal: WeChat Pay callback without WeChat visibility

`WXPayEntryActivity` is how the WeChat OpenSDK returns **app-to-app** payment results (customer pays on the *same* device). On a vending kiosk,
the WeChat app is normally not installed, and this APK (target 33) declares no `<queries>` for `com.tencent.mm`. The more plausible model is that
the customer pays on their **own phone** by scanning a QR code generated server-side ("native"/QR payment), with the result delivered
**server-to-server** to the manufacturer cloud. INFERRED.

## Payment flow model (INFERRED)

```mermaid
sequenceDiagram
  participant C as Customer phone
  participant K as Kiosk (WebView)
  participant M as Manufacturer cloud
  participant G as Payment provider
  participant V as Vend path (socket→app/controller)
  K->>M: order(product)
  M->>G: create payment
  G-->>M: QR payload
  M-->>K: QR to display
  C->>G: scan & pay
  G-->>M: async notification (server-to-server)
  M->>V: vend instruction
  V-->>M: result
```

## Consequence for integration

If this model holds, the authoritative "paid → vend" decision is made by the **manufacturer cloud**. A new local gateway therefore needs to be
connected to that cloud through a supported mechanism (M1/M2), or the machine must be moved to a platform you control (F) through documented
controller interfaces. **No conclusion that integration is possible is drawn yet.** See `architecture/INTEGRATION_FEASIBILITY_MATRIX.md`.
