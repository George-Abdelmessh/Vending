# 05 — Manufacturer Dependencies

## Parties identified in the APK (CONFIRMED identifiers; relationships INFERRED)

| Identifier | Where | Likely role |
|---|---|---|
| `com.chinavem.zfcloud` | Package name / signing namespace for providers | Brand/platform ("ChinaVEM … cloud") |
| `com.mdl668.shop` | All app components | Software developer or white-label template |
| Changzhou JinTeng Software Co Ltd (Changzhou, Jiangsu, CN) | Signing certificate O/OU | Holder of the signing key |
| Qihoo 360 Jiagu | Packer | Third-party protector (not a business party) |

**Action:** confirm which of these is your contractual counterpart and who controls (a) the signing key, (b) the cloud platform, (c) the controller firmware.

## Dependencies that require manufacturer documentation or cooperation

| # | Dependency | Why it is needed | Blocking for |
|---|---|---|---|
| M1 | **Payment-provider configuration / extension mechanism** in the cloud platform | Payment orchestration is INFERRED to be cloud-side | A, B |
| M2 | **Server-to-server integration API** (create order / confirm payment / request vend / vend result / refund), with auth scheme and webhook signing | Lets an independent payment backend participate without modifying the APK | A, B, D |
| M3 | Controller interface specification (physical link, protocol, safety interlocks, drop-sensor semantics) | Needed for any external terminal or replacement app | C, F |
| M4 | Support for an external cashless device (e.g. MDB cashless level 1/3) on the controller | Hardware-terminal route | C |
| M5 | Source code, or a build with a payment extension point, plus the signing process | Source-level modification | E |
| M6 | Signing key ownership / re-signing policy, update channel behaviour | Any modified or replacement APK | E, F, G |
| M7 | Statement of whether the packed build may be unpacked for interoperability analysis, and under what NDA | Code-level verification of payment and vend logic | G, verification |
| M8 | Cloud dependency: can the machine operate without the manufacturer cloud? | Determines vendor lock-in and offline behaviour | D, F |
| M9 | Data protection / transaction-record ownership and export | Reconciliation, audit | All |
| M10 | Update/OTA policy (who pushes APK updates, how often, opt-out) | A modified app would be overwritten or broken | E, G |
