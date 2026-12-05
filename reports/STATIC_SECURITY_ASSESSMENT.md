# Static Security Assessment: SmartVending 1.03 (`com.chinavem.zfcloud`)

_Date: 2026-12-05 · Non-destructive, static only. No exploitation, no live systems, no secret values. APK SHA-256 `c82a5731…bff70acd1`._

## Scope and limitation

Assessment covers the **manifest, resources, network security config, signing, and library metadata**. The application code is encrypted
by a commercial packer, so code-level issues (WebView settings, JS bridges, storage, logging, TLS validation, payment-state handling) are
**not assessable**. They are listed as UNKNOWN, not as "no issue".

Severity scale: Critical / High / Medium / Low / Info, based on business impact for a payment-handling kiosk.

## Summary

| ID | Title | Severity | Confidence |
|---|---|---|---|
| SEC-01 | Cleartext HTTP permitted for all domains | **High** | High (config) / Low (actual use) |
| SEC-02 | Payment-critical logic is unauditable (commercial packer) | **High** (governance) | High |
| SEC-03 | Remote web UI in WebView + cleartext permitted: content-injection risk | Medium–High | Low–Medium |
| SEC-04 | v1+v2-only signing with `minSdk 15`: Janus-class exposure on Android 5.0–6.0 devices | Medium | Medium |
| SEC-05 | fastjson of unverifiable version | Medium | Low |
| SEC-06 | `allowBackup=true` | Medium | Medium |
| SEC-07 | Exported `WXPayEntryActivity`: client-side payment result trust unknown | Medium | Low |
| SEC-08 | Self-update channel integrity unknown (`REQUEST_INSTALL_PACKAGES`) | Medium | Medium |
| SEC-09 | Excessive / sensitive permissions | Medium | High |
| SEC-10 | FileProvider exposes the whole external-storage root | Low–Medium | High |
| SEC-11 | Outdated / pre-release dependencies; very old `minSdk` | Low–Medium | High |
| SEC-12 | Packer crash reporting enabled (third-party data flow) | Low | Low |
| SEC-13 | Exported boot receiver with max priority | Low | High |
| SEC-14 | Long-lived self-signed key held by a third party; no v3 rotation | Info | High |
| SEC-15 | Misdeclared `<uses-feature>` for privileged permissions | Info | High |
| SEC-U | Not assessable: WebView settings, JS bridges, local storage of credentials, logging of transactions, TLS/pinning implementation, error handling | — | — |

---

### SEC-01: Cleartext HTTP permitted for all domains
- **Severity:** High · **Confidence:** High that it is configured; Low that it is used.
- **Description:** `network_security_config` sets `<base-config cleartextTrafficPermitted="true"/>` with no domain restrictions and no pinning.
- **Evidence:** `res/xml/network_config.xml` (`decompiled/smartvending-apktool/res/xml/network_config.xml`); manifest `android:networkSecurityConfig`.
- **Business impact:** Any HTTP traffic (UI, APIs, updates, socket if unencrypted) can be read or altered on the kiosk's network (shared Wi-Fi, compromised router, 4G MITM). Possible outcomes are altered prices or QR codes shown to customers, leaked machine identifiers, and manipulated commands.
- **Remediation:** Disable cleartext globally; allow only TLS 1.2+; consider pinning for the management channel. The manufacturer has to fix this.
- **Limitation:** Whether HTTP is actually used is unknown.

### SEC-02: Payment-critical logic is unauditable (commercial packer)
- **Severity:** High (governance/assurance) · **Confidence:** High
- **Description:** 99.7% of `classes.dex` is an encrypted payload decrypted at runtime by `libjiagu`. Payment-state handling, vend authorisation, and data handling cannot be reviewed.
- **Evidence:** `classes.dex` declared structure ends at 15,504 / 4,545,224 bytes; `com.stub.StubApp`; `assets/libjiagu*.so`.
- **Business impact:** You cannot independently verify financial integrity. Packers also run opaque native code with broad hooks (StubApp hooks asset, resource, media, location, and permission APIs).
- **Remediation:** Obtain contractual security assurances, an unpacked build under NDA, or a third-party audit report from the manufacturer. Keep payment authority **outside** this app (see `architecture/PROPOSED_TRUST_MODEL.md`).

### SEC-03: Remote web UI in WebView with cleartext permitted
- **Severity:** Medium–High · **Confidence:** Low–Medium (depends on A4 and actual URL scheme)
- **Description:** The main UI is a full-screen WebView with no bundled content. If it loads over HTTP, or exposes a JS bridge to native features, network attackers could inject script.
- **Evidence:** `res/layout/activity_index.xml` (`WebView#webView`); SEC-01.
- **Business impact:** Fake payment QR codes (diverting customer funds), UI spoofing, and abuse of native bridge functions.
- **Remediation:** HTTPS-only origin, an origin allow-list in `shouldOverrideUrlLoading`, minimal `@JavascriptInterface` surface limited to the trusted origin, and `setAllowFileAccess(false)`.
- **Limitation:** WebView settings are in packed code (UNKNOWN).

### SEC-04: Janus-class exposure on Android 5.0–6.0
- **Severity:** Medium · **Confidence:** Medium (depends on the fleet's Android version)
- **Description:** Signed with v1 + v2 only and `minSdk 15`. Android 5.0–6.0 verify only v1 signatures, and those versions are affected by CVE-2017-13156 ("Janus") unless patched (Dec 2017 security patch).
- **Evidence:** signing-block parse → `['v2', 'verity-padding']`; `META-INF/____.SF`; `minSdkVersion 15`.
- **Business impact:** On unpatched 5.x/6.x vending boards, a tampered update could pass verification as the genuine app.
- **Remediation:** Confirm the fleet's Android version and patch level. The manufacturer should raise `minSdk` (≥ 24) and add v3 signing.

### SEC-05: fastjson of unverifiable version
- **Severity:** Medium · **Confidence:** Low
- **Description:** Alibaba fastjson is bundled. Versions before 1.2.83 have critical autoType deserialization flaws (e.g. CVE-2022-25845). The version cannot be read.
- **Evidence:** `META-INF/services/javax.ws.rs.ext.*` → `com.alibaba.fastjson.support.jaxrs.FastJsonProvider`.
- **Business impact:** If untrusted JSON (e.g. from the cloud over HTTP, see SEC-01) is parsed with autoType enabled, remote code execution on the kiosk is possible.
- **Remediation:** The manufacturer should confirm fastjson ≥ 1.2.83 with safeMode, or migrate to fastjson2.

### SEC-06: `allowBackup=true`
- **Severity:** Medium · **Confidence:** Medium
- **Description:** App data can be extracted with `adb backup` on devices running Android ≤ 11. Vending boards often run 7–11 with ADB enabled.
- **Evidence:** manifest `<application android:allowBackup="true">`.
- **Business impact:** Machine credentials or tokens stored in app data could be cloned by anyone with physical/USB access.
- **Remediation:** `allowBackup=false`, or `dataExtractionRules`/`fullBackupContent` excluding credentials. Disable ADB on production boards.

### SEC-07: Exported `WXPayEntryActivity`
- **Severity:** Medium · **Confidence:** Low
- **Description:** Required to be exported by the WeChat SDK. Any local app can start it with crafted extras. If the app treats the result delivered here as proof of payment, payment success could be spoofed locally.
- **Evidence:** manifest `com.mdl668.shop.wxapi.WXPayEntryActivity exported=true singleTop`.
- **Business impact:** Possible unpaid dispensing *if* trusted client-side. Not verified, and not tested by design.
- **Remediation:** Treat client-side SDK results as UI hints only; base vend authorisation solely on server-verified payment. Remove the activity if app-to-app pay is unused.

### SEC-08: Self-update channel integrity unknown
- **Severity:** Medium · **Confidence:** Medium
- **Description:** The app downloads and installs APKs (`REQUEST_INSTALL_PACKAGES`, `DownloadDialog`). Android enforces signature continuity for in-place updates, but transport security, hash checks, and the download source are unknown. Cleartext is permitted.
- **Evidence:** manifest permission; `dialog_download.xml`; strings `check_new_version`, `download_in_progress`.
- **Business impact:** A remote code-delivery channel controlled by the manufacturer. Combined with SEC-04 on old devices, it could be a tampering vector.
- **Remediation:** HTTPS plus signed update manifest, and an operator-controlled update approval.

### SEC-09: Excessive / sensitive permissions
- **Severity:** Medium · **Confidence:** High
- **Description:** `MANAGE_EXTERNAL_STORAGE`, `REQUEST_INSTALL_PACKAGES`, `WRITE_SETTINGS`, `KILL_BACKGROUND_PROCESSES`, `READ_PHONE_STATE`, `ACCESS_FINE_LOCATION`, `CAMERA`, plus non-standard permission names.
- **Business impact:** Large blast radius if the app or its remote UI is compromised. Personal-data and privacy obligations apply (location, camera).
- **Remediation:** Least privilege; document why each permission is needed.

### SEC-10: FileProvider exposes external-storage root
- **Severity:** Low–Medium · **Confidence:** High
- **Description:** `<external-path name="external" path="."/>`. The provider is not exported, but any URI the app grants exposes the whole shared-storage tree.
- **Evidence:** `res/xml/file_paths.xml`.
- **Remediation:** Restrict to the update-download subdirectory.

### SEC-11: Outdated / pre-release dependencies; very old `minSdk`
- **Severity:** Low–Medium · **Confidence:** High
- **Evidence:** Material 1.0.0-rc01 (2018 pre-release), Apache HttpCore 4.4.4 (2015), AGP 7.3.0-rc01 (pre-release), `minSdk 15`.
- **Impact:** Unsupported Android versions lack modern TLS defaults and WebView updates.
- **Remediation:** Dependency refresh; raise `minSdk`.

### SEC-12: Packer crash reporting enabled
- **Severity:** Low · **Confidence:** Low
- **Evidence:** `com.tianyu.util.Configuration.ENABLE_CRASH_REPORT = true`.
- **Impact:** Possible transmission of crash/device data to the packer vendor (destination not analysed). Privacy/compliance consideration.
- **Remediation:** Confirm with the manufacturer, and disable if not contractually covered.

### SEC-13: Exported boot receiver with max priority
- **Severity:** Low · **Confidence:** High
- **Evidence:** `BootBroadcastReceiver exported=true`, priority 2147483647. `BOOT_COMPLETED` is a protected broadcast, so external spoofing is not possible, but `exported=true` is unnecessary.
- **Remediation:** `exported=false` (not needed for system broadcasts).

### SEC-14: Signing key characteristics
- **Severity:** Info · **Evidence:** self-signed RSA-2048, valid 2017→2067, held by Changzhou JinTeng Software; no v3 lineage.
- **Impact:** You cannot ship updates to this package; key rotation is impossible without v3. Any modified APK necessarily has a different signature (see blockers).

### SEC-15: Misdeclared `<uses-feature>`
- **Severity:** Info · **Evidence:** `WRITE_SECURE_SETTINGS` and `READ_PRIVILEGED_PHONE_STATE` declared as features.
- **Impact:** Build-quality signal; may indicate the app expects a system/privileged install on the vending board.

### SEC-U: Not assessable (UNKNOWN)
WebView JS/file-access settings, JS bridges, credential storage, financial transaction logging, error handling, TLS validation and pinning
implementation, socket authentication, vend-command authorisation. **These are the most important items for payment integrity and remain open.**

## Incidental sensitive-material log

No credentials, keys, tokens, or merchant identifiers were found in the inspected (unencrypted) artifacts. Resource strings contain no secrets,
and URL scanning of resources found only `schemas.android.com`. The encrypted payload was not inspected.
