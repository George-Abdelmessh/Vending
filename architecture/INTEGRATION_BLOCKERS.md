# Integration Blockers

| ID | Blocker | Class | Evidence | Affects | Resolution path |
|---|---|---|---|---|---|
| B-01 | **Application code is packed (360 Jiagu)**; 99.7% of DEX is encrypted | BLOCKED | `classes.dex` structure ends at 15,504 / 4,545,224 bytes; `com.stub.StubApp`; `assets/libjiagu*.so` | All code-level analysis; G; verification of payment/vend logic | Manufacturer provides an unpacked build or source under NDA (M5/M7). Unpacking ourselves would circumvent a protection mechanism and is **not** done without explicit written authorisation and legal review |
| B-02 | **Signing key held by a third party** (Changzhou JinTeng Software) | BLOCKED (for G/E without vendor) | cert subject; v1+v2 | E, G | Vendor builds/signs, or a separately packaged app (F) |
| B-03 | **No integration surface in APK** (no exported services/providers/intents) | BLOCKED | manifest | D | Vendor-provided interface |
| B-04 | **Payment/vend authority location unknown** (INFERRED cloud) | UNKNOWN | WebView UI, socket service | A, B, all | Manufacturer answers Q1, Q2 |
| B-05 | **No documented server-to-server API** known | UNKNOWN | — | B | M2 |
| B-06 | **Controller interface unknown** (no serial/USB/MDB evidence) | UNKNOWN | `analysis/05` | C, F | M3, M4, physical inspection |
| B-07 | **Payment gateway not specified** | BLOCKED (design detail) | — | Middleware design | Provide gateway name and official docs |
| B-08 | **Vendor OTA self-update** can overwrite or invalidate local changes | CONFIRMED risk | `REQUEST_INSTALL_PACKAGES`, `DownloadDialog` | E, G | Contractual OTA control (M10) |
| B-09 | **Cloud dependency**: UI appears remotely hosted, so offline operation is probably impossible | INFERRED | no bundled UI | F, availability | M8 |
| B-10 | **Contract/NDA status for processing vendor code with Claude** confirmed only by project statement | CONDITIONAL | `CLAUDE.md`, SECURITY_REVIEW #13 | All analysis | Owner to keep written confirmation on file |
| B-11 | **Device fleet facts unknown** (Android version, root, ADB, patch level) | UNKNOWN | `minSdk 15` | SEC-04/06, F | Inventory one machine (Settings → About), non-invasive |
| B-12 | Session ran in **auto permission mode**, not the requested default mode | PROCESS | harness | Governance | Switch mode for future sessions |
