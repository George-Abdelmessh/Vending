# 06 — Payment Integration Surfaces

Candidate places where a new local payment gateway could attach, ranked by how supported and low-risk each is.

| # | Surface | Location | Evidence | Status | Notes |
|---|---|---|---|---|---|
| S1 | **Manufacturer cloud payment-provider configuration** | TB-3 (operator back office) | Payment INFERRED cloud-side | **INSUFFICIENT EVIDENCE**: needs docs/back-office access | Lowest-risk if your gateway is (or can be) on their supported list |
| S2 | **Manufacturer server-to-server "external payment" / open API** | TB-3 ↔ your backend | Common in cloud vending platforms; not observed here | **INSUFFICIENT EVIDENCE** | Ideal path: your backend handles the gateway and tells their cloud "order X paid" through an authenticated API |
| S3 | Web UI customisation (payment page / QR source) | Remote web app shown in WebView | WebView CONFIRMED; remote INFERRED | **INSUFFICIENT EVIDENCE**; requires manufacturer cooperation | Changing what the kiosk *displays* is useless unless the vend authorisation also trusts your gateway |
| S4 | External cashless device on controller (e.g. MDB) | TB-5 | No evidence | **INSUFFICIENT EVIDENCE**; physical inspection + docs | Independent of the APK if the controller supports it |
| S5 | Android IPC (intents, bound service, provider) | TB-2 | **None exported** | **BLOCKED** (no surface) | Companion app cannot plug in |
| S6 | `WXPayEntryActivity` | TB-2 | Exported, SDK-specific | **NOT AN INTEGRATION SURFACE** | Injecting results there would amount to simulating payment. **Excluded** |
| S7 | Modify the APK | TB-2 | Packed + vendor-signed | **BLOCKED** (see blockers B-01, B-02) | — |
| S8 | Replace the app / platform using documented controller interface | TB-2 + TB-5 | Controller link UNKNOWN | **INSUFFICIENT EVIDENCE** | Full control, highest effort, needs M3 |

Explicitly out of scope: any surface that would alter payment status inside the vendor app, replay or forge provider notifications, or trigger
dispensing without verified payment.
