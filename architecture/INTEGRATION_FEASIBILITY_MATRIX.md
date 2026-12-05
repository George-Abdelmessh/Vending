# Integration Feasibility Matrix

_Date: 2026-12-05 · Based on static evidence (packed APK). No success probabilities are given; classifications reflect evidence available today._

Classifications: **Feasible** · **Conditionally feasible** (feasible if named conditions are met) · **Blocked** · **Insufficient evidence**

## Summary

| | Approach | Classification | Key condition / blocker |
|---|---|---|---|
| A | Manufacturer-supported payment provider configuration | **Insufficient evidence** | Need back-office/docs. Is your gateway (or a generic "custom provider") supported? |
| B | Official manufacturer payment SDK / extension (incl. server-to-server open API) | **Insufficient evidence** | Need manufacturer to confirm an extension API exists |
| C | Manufacturer-supported external payment terminal | **Insufficient evidence** | Controller cashless support (e.g. MDB) unknown; no APK evidence |
| D | Separate Android companion app using documented interfaces | **Blocked** (today) | No exported IPC surface; no documented interface. Reopens only if the manufacturer provides one |
| E | Source-level modification with manufacturer-provided source | **Conditionally feasible** | Manufacturer provides source + build/signing process + OTA coordination |
| F | Independently maintained replacement app on supported machine interfaces | **Conditionally feasible / Insufficient evidence** | Documented controller protocol and safety semantics; cloud independence |
| G | Authorized APK modification | **Blocked** | 360 Jiagu packing; vendor-held signing key; OTA overwrite; unauditable base |

## Detailed assessment

| Criterion | A. Provider config | B. Official SDK / open API | C. External terminal | D. Companion app | E. Source mod (vendor source) | F. Replacement app | G. APK modification |
|---|---|---|---|---|---|---|---|
| Technical feasibility | Unknown. Payment appears cloud-side (INFERRED) | Unknown. Common in cloud vending platforms; not observed | Unknown. No terminal evidence in APK; depends on controller | **No surface**: no exported services/providers/intents | Feasible if source is given | Feasible if controller is documented | Requires unpacking (circumvention) + rebuild |
| Security | Best: vendor-maintained, no code changes | Good if API is authenticated + signed webhooks | Good: certified terminals keep card data out of Android | n/a | Depends on vendor code quality (SEC-U unknown) | Fully under your control; you own all risks | Poor: unauditable base, custom signing, breaks vendor trust chain |
| Financial integrity | Vendor-defined; verify reconciliation | Strong if your backend verifies gateway evidence and the vendor binds vend to a paid order | Strong (terminal authorises before vend) | n/a | Depends | Strong if designed per PROPOSED_TRUST_MODEL | Weak: no visibility into vend authorisation |
| Manufacturer dependency | High | High | Medium (controller support) | High | Very high | Low once built; high for docs up front | High (cloud still required) |
| Signing requirements | None | None (server-side) | None | Your own key for companion | Vendor key (vendor builds) or new package | Your own key / new package | New key → **cannot update in place**; separate package |
| Hardware compatibility | Unchanged | Unchanged | Requires compatible port/protocol | Unchanged | Unchanged | Must implement controller protocol safely | Unchanged but unverified |
| Implementation effort | Low | Low–Medium (our middleware) | Medium (hardware + certification) | — | Medium–High | High | High and fragile |
| Maintainability | High | High | High | — | Medium (fork drift) | Medium (full ownership) | Very low |
| Update compatibility | Automatic | Good (API versioned) | Good | — | Must re-merge each vendor release | Independent | Broken by every vendor OTA |
| Deployment feasibility | Config change | Backend deploy + vendor enablement | Hardware install per machine | — | Vendor-signed release or side-load | Per-machine install, may need board access | Side-load with signature conflict |
| Rollback | Trivial (switch back) | Easy (disable provider) | Easy (disconnect) | — | Reinstall vendor build | Reinstall vendor app (if retained) | Uninstall/reinstall; data loss risk |
| Missing documentation | M1, M9 | M2, M8, M9 | M3, M4 | All | M5, M6, M10 | M3, M6, M8 | M7 + signing/OTA |

## Evidence references

- Packing & recovery limits: `analysis/02-DECOMPILATION-REPORT.md`
- No IPC surface: `analysis/03-COMPONENT-INVENTORY.md`
- Cloud-side payment inference: `analysis/03-APPLICATION-ARCHITECTURE.md` (A4, A7), `analysis/06-PAYMENT-ARCHITECTURE.md`
- Hardware unknowns: `analysis/05-HARDWARE-ARCHITECTURE.md`
- Signing: `analysis/01-APK-FINGERPRINT.md`, SEC-04/SEC-14
