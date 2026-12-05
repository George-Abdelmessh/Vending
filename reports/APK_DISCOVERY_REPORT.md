# APK Discovery Report: SmartVending 1.03

_Date: 2026-12-05 · Input `input/SmartVending_V1.03_2026.04.03.apk` · SHA-256 `c82a573186d73f6f9547e96cb1625fc4791e8628464ffa4454c5091bff70acd1` (verified unchanged at start, after decompilation, and at end)_
_Classification legend: CONFIRMED · INFERRED · UNKNOWN · BLOCKED_

---

## 1. Executive summary (for the business owner)

- **What the app is:** a Chinese-market vending kiosk app (`com.chinavem.zfcloud`, "自动售货机 / SmartVending" v1.03). It is mainly a **frame
  that shows a web page**. The shop screens, and very likely prices and payment, are served from the manufacturer's cloud.
- **Why we could not see more:** the app is **locked with a commercial protection product (360 Jiagu)**. Its real program code is encrypted
  inside the file and only decrypted on the machine at runtime. We did not break that protection; doing so would exceed the permissions of this project.
- **What this means for adding your payment gateway:** the "payment received → release product" decision almost certainly happens in the
  **manufacturer's cloud, not in the app**. Changing the app would therefore not help, and it is also blocked by the protection and by
  the manufacturer owning the signing key.
- **Recommended path:** ask the manufacturer whether (a) your gateway can be configured in their platform, or (b) they offer an API through which an
  external payment system can confirm payments. If neither exists, fall back to a certified external payment terminal or a replacement controller app,
  both of which need hardware documentation.
- **Security:** several weaknesses (unencrypted web traffic allowed, old Android support, unverifiable libraries). Because the code is hidden, **payment
  integrity of the existing app cannot be independently verified.** Your new gateway should therefore never rely on the app for proof of payment.
- **Status:** integration is **not yet shown to be possible**. It depends on manufacturer answers. No code has been changed or built.

## 2. APK technical profile

| Item | Value | Class |
|---|---|---|
| Package / label | `com.chinavem.zfcloud` / `自动售货机`, en `SmartVending` | CONFIRMED |
| Version | name 1.03, code 1 (filename agrees; DEX timestamp 2026-04-03) | CONFIRMED |
| Size | 11,093,222 bytes | CONFIRMED |
| SDK | min 15, target 33, compile 33; AGP 7.3.0-rc01 | CONFIRMED |
| ABIs | arm64-v8a, armeabi-v7a, armeabi, x86, x86_64 | CONFIRMED |
| DEX | 1 file, 4 stub classes, 99.7% encrypted payload | CONFIRMED |
| Native | ZBar + libiconv (barcode); 360 Jiagu runtime in assets | CONFIRMED |
| Signing | v1+v2; RSA-2048 self-signed, Changzhou JinTeng Software Co Ltd, valid 2017–2067, SHA-256 `9A:98:F2:82:…:91:70:EE` | CONFIRMED |
| Details | `analysis/01-APK-FINGERPRINT.md` / `.json` | |

## 3. Application framework

Native Android shell (Java/Kotlin; Kotlin INFERRED) hosting a **full-screen WebView** (CONFIRMED) with no bundled web assets, so the UI is remote
(INFERRED, medium). Packed with **Qihoo 360 Jiagu** (CONFIRMED). HTTP: OkHttp, Apache HttpCore 4.4.4, fastjson, WebView, plus a persistent socket service
(CONFIRMED components; endpoints UNKNOWN).

## 4. Architecture overview

Components: `StubApp` (packer) → `LoadingActivity` (splash) → `IndexActivity` (WebView), `ScanQrcodeActivity` (ZBar), `DownloadDialog` (self-update),
`WXPayEntryActivity` (WeChat SDK callback, exported), `SocketService` (persistent foreground service), `BootBroadcastReceiver` (auto-start).
Internal pattern: UNKNOWN (custom/hybrid). Business logic is INFERRED to be server-side. No exported integration surface.
→ `analysis/03-APPLICATION-ARCHITECTURE.md`, `03-COMPONENT-INVENTORY.md`, `03-DEPENDENCY-INVENTORY.md`

## 5. Existing business functionality

CONFIRMED: boot auto-start, splash, permission and keep-alive prompts, self-update, QR scanning, WebView UI. INFERRED: cloud catalog, pricing, orders,
QR payment, remote management, status/location reporting. UNKNOWN: cart, inventory, cancellation, refunds, delivery confirmation, failure handling,
offline mode, in-flight restart recovery, admin functions.
→ `analysis/04-BUSINESS-WORKFLOW.md`, `04-FEATURE-INVENTORY.md`, `04-ORDER-LIFECYCLE.md`

## 6. Hardware integration overview

**No hardware I/O library** (serial, USB, MDB, Bluetooth stack) ships in the APK, and there are no USB host declarations (CONFIRMED absence). The controller link is UNKNOWN.
Hypotheses: network-connected controller (most consistent), pure-Java serial on a rooted board, separate system service, or system-installed native library.
No hardware was contacted. → `analysis/05-HARDWARE-ARCHITECTURE.md`

## 7. Existing payment architecture

Payment methods UNKNOWN. The most likely model is QR mobile payment orchestrated by the manufacturer cloud (INFERRED). `WXPayEntryActivity` exists, but
WeChat visibility (`<queries>`) is missing, so app-to-app payment is probably vestigial (INFERRED). No terminal, NFC, or card evidence. No payment extension
interface in the APK (CONFIRMED). The manufacturer backend is very likely mandatory (INFERRED).
→ `analysis/06-PAYMENT-ARCHITECTURE.md`, `06-PAYMENT-TRUST-BOUNDARIES.md`, `06-PAYMENT-INTEGRATION-SURFACES.md`

## 8. Security findings

High: SEC-01 cleartext permitted globally; SEC-02 payment logic unauditable (packed). Medium: SEC-03 remote WebView content-injection risk, SEC-04 Janus
exposure on Android 5–6, SEC-05 fastjson version unknown, SEC-06 `allowBackup`, SEC-07 exported WeChat callback trust unknown, SEC-08 self-update
integrity unknown, SEC-09 excessive permissions. Low/Info: SEC-10 to SEC-15. Key code-level items are **not assessable**.
No secrets were found in the inspected artifacts. → `reports/STATIC_SECURITY_ASSESSMENT.md`

## 9. Integration feasibility comparison

| Approach | Classification |
|---|---|
| A. Manufacturer provider configuration | Insufficient evidence |
| B. Official SDK / server-to-server open API | Insufficient evidence |
| C. External payment terminal | Insufficient evidence |
| D. Companion Android app | Blocked (no interface) |
| E. Source modification with vendor source | Conditionally feasible |
| F. Replacement app on documented interfaces | Conditionally feasible / Insufficient evidence |
| G. APK modification | Blocked |

→ `architecture/INTEGRATION_FEASIBILITY_MATRIX.md`

## 10. Recommended integration approach

Supported **server-side integration** with the manufacturer (A, then B). Our middleware verifies gateway evidence and informs the vendor's vend authority
through a documented, authenticated API. C and F are fallbacks; G is excluded.
→ `architecture/RECOMMENDED_INTEGRATION_APPROACH.md`, `PROPOSED_PAYMENT_MIDDLEWARE.md`, `PROPOSED_TRUST_MODEL.md`

## 11. Required manufacturer documentation

1. Identity of the contractual manufacturer vs. software developer (ChinaVEM / mdl668 / Changzhou JinTeng).
2. Supported payment providers and how to add one (M1).
3. Server-to-server external-payment API: order lookup, mark-paid, vend request/result, refund, auth scheme, webhook signing, sandbox (M2).
4. Order-state authority and vend authorisation flow (Q1, Q2, Q4).
5. Controller interface and safety semantics; cashless-device (MDB) support (M3, M4).
6. Cloud dependency and offline behaviour (M8); data ownership/export (M9).
7. OTA/update policy and signing-key ownership (M6, M10).
8. Security posture: TLS-only?, fastjson version, WebView bridge policy, packer data flows (SEC-01/05/03/12).
9. Permission (and NDA terms) for unpacked-build review, if code-level verification is required (M7).

## 12. Required payment gateway documentation

Gateway identity and licence/region; merchant onboarding requirements; supported methods (QR, wallet, card); API authentication model; payment
initiation flow and QR/redirect format; **webhook/notification signing and verification**; status-query API; idempotency semantics; expiry/cancel/void;
refunds (full/partial, async); settlement/reconciliation reports; sandbox/test environment; rate limits; certification requirements; PCI/data-protection
obligations; error codes. *(Nothing about the gateway has been assumed.)*

## 13. Signing and deployment constraints

- The APK is signed with a key held by Changzhou JinTeng Software. **Any modified build gets a different signature**, so it cannot update the installed app
  in place and would need uninstall/reinstall as a different signer, breaking vendor OTA. (CONFIRMED platform behaviour.)
- No v3 signing, so no key rotation. v1+v2 with `minSdk 15` creates Janus exposure on Android 5–6 boards (SEC-04).
- The vendor app self-updates (`REQUEST_INSTALL_PACKAGES`). Any local change can be superseded (B-08).
- Deployment of anything on the kiosk needs physical/ADB access, and possibly system privileges (misdeclared privileged features, SEC-15).

## 14. Unresolved technical blockers

B-01 packed code · B-02 third-party signing key · B-03 no IPC surface · B-04 vend authority location · B-05 no known open API · B-06 controller interface ·
B-07 gateway unspecified · B-08 vendor OTA · B-09 cloud dependency · B-10 NDA confirmation · B-11 device fleet facts · B-12 permission mode.
→ `architecture/INTEGRATION_BLOCKERS.md`

## 15. Recommended next implementation phase

**Phase 11: Vendor & Gateway Discovery (non-code).**
1. Send manufacturer questionnaire (§11, M1–M10, Q1–Q7). Request operator back-office read-only access.
2. Name the payment gateway and collect official docs (§12).
3. Non-invasive machine survey: Android version/patch level, controller board photos (powered off).
4. *Optional, requires your explicit approval:* destination-only network observation of a **test** machine.
5. Decision gate using the flowchart in `RECOMMENDED_INTEGRATION_APPROACH.md`.

Only after the gate: design the middleware against real APIs (approach B), with a sandbox-only proof of concept. No production payments and no hardware
activation until a separate, approved test plan exists.

---

### Method and evidence notes
- Tools: skill `android-reverse-engineering` @ `0c7cf898` (`check-deps.sh`, `decompile.sh`), project-local `scripts/fingerprint-local.sh` (one-line temp-dir change),
  jadx 1.5.7, apktool 3.0.3 (decode only), aapt2/dexdump (build-tools 36.0.0), keytool, Python stdlib parsers. All local, all inside the sandbox.
- No network requests, no manufacturer or gateway contact, no uploads, no APK modification, build, signing, or installation, no device interaction.
- **Decompilation success ≠ buildable project.** The output here is a packer stub and resources only.
