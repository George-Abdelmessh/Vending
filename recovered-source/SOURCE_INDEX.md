# Source Index

Every recovered code file, its responsibility, and a link. All business classes are **NOT RECOVERED** (encrypted payload) and are listed at the end.

> **Runtime-recovered code** (once you supply authorized DEX): after running `scripts/process-dex/process-dex.sh`, the manufacturer classes and
> an auto-generated, links-only index appear at **`app-src/java/`** and **`app-src/SOURCE_INDEX_GENERATED.md`**. That generated file — not this one —
> is the primary navigation for recovered `com.mdl668.shop` source. This file covers what was recovered **statically** (the stub + resources).

## Recovered Java (`java/`)

| File | Responsibility | Fidelity |
|---|---|---|
| [`com/stub/StubApp.java`](java/com/stub/StubApp.java) | 360 Jiagu **Application loader**. Declares the many `native` methods (`interfaceN`, `n01…`, `mark`) and loads `libjiagu` from assets; decrypts and installs the real app at runtime. This is the true `android:name` of `<application>`. | 6 `JADX WARN` markers (packer control flow); preserved as-is |
| [`com/tianyu/util/a.java`](java/com/tianyu/util/a.java) | String-deobfuscation helper (character-shift decode `a(String)`) used by the stub to hide class/method names | Clean |
| [`com/tianyu/util/DtcLoader.java`](java/com/tianyu/util/DtcLoader.java) | Loads `libjgdtc.so` (optional packer module; not shipped in this APK). Resolves the native lib dir for `com.chinavem.zfcloud` | Clean |
| [`com/tianyu/util/Configuration.java`](java/com/tianyu/util/Configuration.java) | Packer flags: `ENABLE_CRASH_REPORT=true`, `ENABLE_PT=true` | Clean |
| [`com/chinavem/zfcloud/R.java`](java/com/chinavem/zfcloud/R.java) | Generated resource-ID constants (2554 lines). Not logic | Clean |
| [`kotlin/coroutines/jvm/internal/DebugProbesKt.java`](java/kotlin/coroutines/jvm/internal/DebugProbesKt.java) | Standard kotlinx-coroutines debug probe shim | Clean |

## Recovered smali (`smali/`)
Baksmali disassembly of the same 4 stub classes — [`com/stub/StubApp.smali`](smali/com/stub/StubApp.smali),
[`com/tianyu/util/a.smali`](smali/com/tianyu/util/a.smali),
[`com/tianyu/util/DtcLoader.smali`](smali/com/tianyu/util/DtcLoader.smali),
[`com/tianyu/util/Configuration.smali`](smali/com/tianyu/util/Configuration.smali). Use these to cross-check the JADX Java where it flagged warnings.

## Recovered resources (`resources/`, `manifest/`)
| Path | Responsibility |
|---|---|
| [`manifest/AndroidManifest.xml`](manifest/AndroidManifest.xml) | Components, permissions, exported flags, service FGS types |
| [`resources/res/layout/activity_index.xml`](resources/res/layout/activity_index.xml) | Main screen: full-screen `WebView#webView` + hidden `helpBtn` |
| [`resources/res/layout/activity_loading.xml`](resources/res/layout/activity_loading.xml) | Splash + `#version` text |
| [`resources/res/layout/activity_scanqrcode.xml`](resources/res/layout/activity_scanqrcode.xml) | `ZBarView#zbarview` camera scanner |
| [`resources/res/layout/dialog_download.xml`](resources/res/layout/dialog_download.xml) | APK self-update progress UI |
| [`resources/res/xml/network_config.xml`](resources/res/xml/network_config.xml) | **Cleartext permitted for all domains** |
| [`resources/res/xml/file_paths.xml`](resources/res/xml/file_paths.xml) | FileProvider: whole external-storage root |
| [`resources/res/values/strings.xml`](resources/res/values/strings.xml) | 15 app strings (update, permissions, background service) |

## Native analysis (`native/`)
[`libzbarjni.symbols.txt`](native/libzbarjni.symbols.txt) · [`libiconv.symbols.txt`](native/libiconv.symbols.txt) · [`README.md`](native/README.md)

## Dependencies (`dependencies/`)
[`COMPILED_DEPENDENCIES.txt`](dependencies/COMPILED_DEPENDENCIES.txt) — 45 library versions (metadata only; library code encrypted).

## NOT RECOVERED — business classes (declared in manifest, bodies encrypted)

| Class | Expected responsibility | Status |
|---|---|---|
| `com.mdl668.shop.activity.LoadingActivity` | Launcher / splash / init | NOT RECOVERED |
| `com.mdl668.shop.activity.IndexActivity` | Hosts the WebView vending UI | NOT RECOVERED |
| `com.mdl668.shop.activity.ScanQrcodeActivity` | QR/barcode scanning | NOT RECOVERED |
| `com.mdl668.shop.dialog.DownloadDialog` | APK self-update | NOT RECOVERED |
| `com.mdl668.shop.wxapi.WXPayEntryActivity` | WeChat Pay callback | NOT RECOVERED |
| `com.mdl668.shop.service.SocketService` | Persistent connection (cloud/device) | NOT RECOVERED |
| `com.mdl668.shop.broadcast.BootBroadcastReceiver` | Auto-start on boot | NOT RECOVERED |
| `com.mdl668.shop.*` (all other) | Networking, product, order, payment, hardware, persistence | NOT RECOVERED |
| Bundled libraries (AndroidX, OkHttp, fastjson, Kotlin stdlib, WeChat SDK, BGAQRCode, EasyPermissions) | — | NOT RECOVERED (in payload) |
