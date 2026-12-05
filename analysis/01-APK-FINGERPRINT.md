# 01 — APK Fingerprint

_Date: 2026-12-05 · Input: `input/SmartVending_V1.03_2026.04.03.apk` · SHA-256 `c82a5731…bff70acd1` (verified)_
_Method: `scripts/fingerprint-local.sh` (sandbox-safe copy of the skill's `fingerprint.sh`, see 00-PREFLIGHT note C), `aapt2 dump badging/xmltree`,
`dexdump -f`, `unzip -l`, `keytool -printcert -jarfile`, read-only signing-block parser. No secrets or string values were extracted._

## Headline

> **The application is protected by a commercial packer (Qihoo 360 "Jiagu").** The only DEX contains 4 stub classes; 99.7% of it is an
> opaque, appended payload decrypted at runtime by native code. The real application logic, including vending, payment, and hardware code,
> is **not statically readable**. See `02-DECOMPILATION-REPORT.md`.

## Identity

| Property | Value | Class | Evidence |
|---|---|---|---|
| Package name | `com.chinavem.zfcloud` | CONFIRMED | `aapt2 dump badging` |
| Application label | `自动售货机` (default, "Automatic vending machine"); `SmartVending` (`values-en*`) | CONFIRMED | badging + `res/values-en/strings.xml` `app_name` |
| versionName / versionCode | `1.03` / `1` | CONFIRMED | badging. The filename's `V1.03` matches; the filename date `2026.04.03` matches the `classes.dex` ZIP entry timestamp `04-03-2026 16:57` |
| Code namespace | `com.mdl668.shop.*` (activities, service, receiver) differs from the package name | CONFIRMED | manifest component names |
| APK size | 11,093,222 bytes | CONFIRMED | `stat` |
| minSdk / targetSdk / compileSdk | 15 / 33 / 33 (Android 13) | CONFIRMED | badging, `apktool.yml` |
| Build tool | Android Gradle Plugin 7.3.0-rc01 | CONFIRMED | `META-INF/com/android/build/gradle/app-metadata.properties` |
| CPU ABIs | `arm64-v8a`, `armeabi-v7a`, `armeabi`, `x86`, `x86_64` | CONFIRMED | badging `native-code` |
| DEX files | **1** (`classes.dex`, 4,545,224 bytes; 4 class defs, 312 strings, 177 method ids) | CONFIRMED | `dexdump -f` |

## Framework

| Conclusion | Class | Evidence | Confidence |
|---|---|---|---|
| Native Android shell (Java and/or Kotlin), no Flutter/RN/Cordova/Xamarin | CONFIRMED | fingerprint: no cross-platform markers; no `libflutter`, `libhermes`, `assets/www`, `assemblies/` | High |
| Kotlin used | INFERRED | `kotlin/*.kotlin_builtins`, `DebugProbesKt.bin`, kotlinx-coroutines 1.6.1 service files. No `.kotlin_module` (stripped) | Medium |
| **Hybrid: primary UI is a WebView** | CONFIRMED (layout) / INFERRED (remote content) | `res/layout/activity_index.xml` = `RelativeLayout > WebView#webView + ImageView#helpBtn(gone)`; **no HTML/JS assets in APK** → content must be loaded from a URL or generated in code | High that UI is WebView; Medium that it is remote |
| Packed with **Qihoo 360 Jiagu** | CONFIRMED | `assets/libjiagu.so`, `libjiagu_a64.so`, `libjiagu_x64.so`, `libjiagu_x86.so`, `assets/.jgapp`; `Application = com.stub.StubApp`; stub classes `com.tianyu.util.*`; `StubApp` declares dozens of `native` methods and loads `libjiagu` | High |

## Obfuscation / protection indicators

| Indicator | Finding |
|---|---|
| DEX packing/encryption | **HIGH.** 4,529,720 bytes (99.7%) of `classes.dex` lie beyond the declared DEX data section; the payload is not parseable as DEX |
| Name obfuscation | Cannot be assessed: the payload is not readable. The skill script's "LOW" verdict counts root-level ZIP dirs only and is **not meaningful** for packed apps |
| Resource path shortening | Yes: `res/gG.9.png` etc. (AGP resource optimisation). Logical names recovered by apktool via `resources.arsc` |
| String encryption in stub | Yes: `com.tianyu.util.a.a()` decodes obfuscated literals |
| Baseline profile | `assets/dexopt/baseline.prof` (format v010) is present but stores type indices only. No class names are recoverable without the original DEX |

## Native libraries

| Library | ABIs | Purpose | Class |
|---|---|---|---|
| `lib/*/libzbarjni.so` | all 5 | ZBar barcode/QR decoder (47 `Java_net_sourceforge_zbar_*` JNI exports) | CONFIRMED |
| `lib/*/libiconv.so` | all 5 | Character-set conversion (ZBar dependency) | CONFIRMED |
| `assets/libjiagu*.so` | 4 variants | 360 Jiagu packer runtime (loaded by the stub from assets) | CONFIRMED |
| `libjgdtc.so` | — | Referenced by `DtcLoader`, **not present** in the APK (optional packer module) | CONFIRMED absent |

**No serial-port, USB, MDB, Bluetooth-stack, or vendor hardware library is shipped.**

## Third-party SDKs (visible evidence only)

| SDK | Version | Evidence | Class |
|---|---|---|---|
| AndroidX (appcompat 1.6.1, core 1.9.0, lifecycle 2.5.1, activity 1.6.0, fragment 1.3.6, startup 1.1.1, emoji2 1.2.0, …) | see 03-DEPENDENCY-INVENTORY | `META-INF/*.version` (45 files) | CONFIRMED |
| Material Components | 1.0.0-rc01 | `META-INF/*.version` | CONFIRMED |
| kotlinx-coroutines | 1.6.1 | `.version` + `META-INF/services` | CONFIRMED |
| OkHttp | unknown | `okhttp3/internal/publicsuffix/publicsuffixes.gz`; fingerprint HTTP stack = OkHttp | CONFIRMED (presence) |
| Apache HttpCore | 4.4.4 | `org/apache/http/version.properties`, `META-INF/DEPENDENCIES` | CONFIRMED |
| Alibaba **fastjson** | unknown | `META-INF/services/javax.ws.rs.ext.*` → `com.alibaba.fastjson.support.jaxrs.FastJsonProvider` | CONFIRMED (presence) |
| BGAQRCode (ZBar view) | unknown | layout uses `cn.bingoogolapple.qrcode.zbar.ZBarView` | CONFIRMED |
| EasyPermissions | unknown | manifest `pub.devrel.easypermissions.AppSettingsDialogHolderActivity` | CONFIRMED |
| WeChat OpenSDK | unknown | `com.mdl668.shop.wxapi.WXPayEntryActivity` (naming convention required by WeChat Pay SDK) | INFERRED |
| Qihoo 360 Jiagu | unknown | see above | CONFIRMED |

Not detected: Retrofit, Gson, Moshi, Hilt/Dagger/Koin, Firebase, Play Services, analytics SDKs, Stripe/Braintree/PayU, Alipay SDK markers.
The packed payload could hide further SDKs, so **absence is not proof**.

## Permission categories (32 declared)

| Category | Permissions |
|---|---|
| Network | `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`, `CHANGE_WIFI_STATE`, non-standard `ACCESS_BACKGROUND_NETWORK`, `BACKGROUND_NETWORK_ACCESS` |
| Storage | `READ/WRITE_EXTERNAL_STORAGE`, **`MANAGE_EXTERNAL_STORAGE`**, `requestLegacyExternalStorage=true` |
| Device identity | `READ_PHONE_STATE` |
| Location | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` |
| Camera | `CAMERA`, `FLASHLIGHT` |
| Persistence / background | `RECEIVE_BOOT_COMPLETED`, `WAKE_LOCK`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_DATA_SYNC`, `USE_EXACT_ALARM`, `RECEIVE_USER_PRESENT` |
| System control (kiosk-like) | `WRITE_SETTINGS`, `KILL_BACKGROUND_PROCESSES`, `RESTART_PACKAGES`, `GET_TASKS`, `BROADCAST_STICKY` |
| App installation | **`REQUEST_INSTALL_PACKAGES`** (self-update) |
| Connectivity | `BLUETOOTH` (legacy only; no `BLUETOOTH_CONNECT/SCAN`) |
| Notifications / UX | `POST_NOTIFICATIONS`, `VIBRATE` |
| App-defined | `com.chinavem.zfcloud.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (signature; AndroidX-generated) |
| Misdeclared | `WRITE_SECURE_SETTINGS` and `READ_PRIVILEGED_PHONE_STATE` declared as **`<uses-feature>`**, not as permissions (likely a developer error; makes the app un-installable from stores that filter on features) |

No USB host feature/permission and no `USB_DEVICE_ATTACHED` intent filter.

## Signing certificate (public metadata only)

| Field | Value |
|---|---|
| Schemes | **v1 (JAR) + v2**; no v3/v3.1 (no key-rotation lineage) |
| v1 signer file | `META-INF/____.SF` / `____.RSA` (non-standard alias name) |
| Subject = Issuer (self-signed) | `CN=<individual developer name – redacted>, OU/O=Changzhou JinTeng Software Co Ltd, L=ChangZhou, ST=JiangSu, C=CN` |
| Key / algorithm | RSA 2048, SHA256withRSA |
| Serial | `55b50cec` |
| Validity | 2017-08-06 → 2067-07-25 |
| SHA-256 cert fingerprint | `9A:98:F2:82:DB:AC:53:9D:7B:7C:FF:25:7F:5B:27:AB:9A:B0:F0:53:A6:B5:1A:EE:EE:B6:92:C9:33:91:70:EE` |

**Observation:** three different organisational identities appear: package `com.chinavem…` ("ChinaVEM"), code `com.mdl668.shop…`, and
signer "Changzhou JinTeng Software Co Ltd". The software developer may differ from the machine brand (white-label). **You need to confirm
which party is the contractual manufacturer and who controls the signing key.**

## Resource structure

- 513 `res/` entries (shortened names), 185 decoded resource directories, 87 string locales (almost all AndroidX/Material translations).
- App-specific resources: 6 layouts (`activity_index`, `activity_loading`, `activity_scanqrcode`, `dialog_download`, `dialog_loading`,
  `dialog_request_permission`), 15 app strings (permissions, background service, update/download, exit), `xml/network_config.xml`, `xml/file_paths.xml`.
- `assets/`: only Jiagu libraries, `.jgapp`, and baseline profiles. **No bundled web UI.**

## HTTP client technologies

OkHttp (CONFIRMED present), Apache HttpCore 4.4.4 (CONFIRMED), Android WebView (CONFIRMED), fastjson for JSON (CONFIRMED present).
A persistent socket channel is INFERRED from `com.mdl668.shop.service.SocketService` (the protocol, WebSocket or raw TCP, is UNKNOWN).
Endpoints: **UNKNOWN**. No URLs exist in resources (only `schemas.android.com`), and the code holding them is encrypted.
