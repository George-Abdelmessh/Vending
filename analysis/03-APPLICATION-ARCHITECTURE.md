# 03 — Application Architecture

_Date: 2026-12-05 · Evidence base: decoded manifest, layouts, resources, META-INF, native lib inventory. Application code is packed (see 02)._

## Summary

The APK is a **thin native kiosk shell around a WebView**, wrapped in a 360 Jiagu packer. Native responsibilities that can be identified
from the manifest are: start at boot, a splash/update screen, a QR scanner, a persistent foreground socket service, a WeChat Pay callback
entry, and an APK self-updater. The vending UI itself (catalog, cart, checkout) is **INFERRED to be a remotely hosted web application**,
because the main screen is a full-screen `WebView` and no web assets are bundled.

Architecture pattern: **custom / hybrid shell (UNKNOWN internal pattern).** No MVP/MVVM/Clean evidence is observable. AndroidX lifecycle
and ViewModel libraries are linked (2.5.1), but they are transitive dependencies of appcompat, so this proves nothing about the app's own pattern.

## Observed vs inferred

| # | Conclusion | Class | Evidence | Confidence | Limitation |
|---|---|---|---|---|---|
| A1 | Real entry point is `com.stub.StubApp` (packer), which then loads the original Application class (name unknown) | CONFIRMED / UNKNOWN | manifest `application@name`; `StubApp.java` | High | Original Application class not visible |
| A2 | Launcher = `LoadingActivity` (splash + version label) | CONFIRMED | manifest MAIN/LAUNCHER; `activity_loading.xml` has two `ImageView`s + `TextView#version` | High | Logic unknown |
| A3 | Main screen = `IndexActivity` hosting a full-screen `WebView` | CONFIRMED | `activity_index.xml`: `WebView#webView`, hidden `ImageView#helpBtn` | High | — |
| A4 | Vending UI is web content loaded from a remote server | INFERRED | A3 + no `assets/www`/HTML; cleartext allowed; zero app UI strings for products/prices/payment | Medium | Could also be HTML generated in code; URL unknown |
| A5 | Native↔Web bridge (`addJavascriptInterface`) exists | INFERRED | Hardware/QR/socket features must be reachable from the web UI somehow | Low–Medium | Cannot confirm; code packed |
| A6 | `SocketService`: long-lived foreground service, survives task removal, type `dataSync\|mediaPlayback\|location\|connectedDevice` | CONFIRMED (declaration) | manifest `stopWithTask=false`, `foregroundServiceType`; strings `background_service_running` | High | Protocol/peer unknown |
| A7 | `SocketService` is the remote-management / order-push channel to the manufacturer cloud | INFERRED | name + background-persistence strings ("keep your device connection stable … message notifications, real-time status") | Medium | Might instead talk to a local controller |
| A8 | `connectedDevice` FGS type suggests the service also talks to an external device (controller/peripheral) | INFERRED | FGS type flag | Low | Flag may be over-declared |
| A9 | Auto-start on boot | CONFIRMED (declaration) | `BootBroadcastReceiver` for `BOOT_COMPLETED`, priority 2147483647 | High | — |
| A10 | APK self-update (download + install) | INFERRED (strong) | `DownloadDialog` activity, `dialog_download.xml` progress UI, strings `check_new_version`, `download_in_progress`; `REQUEST_INSTALL_PACKAGES`; FileProvider over external storage | High | Update source/integrity checks unknown |
| A11 | QR/barcode scanning with the device camera | CONFIRMED | `ScanQrcodeActivity` → `ZBarView`; `libzbarjni.so`; `CAMERA` | High | Purpose (admin binding vs payment-code scan) UNKNOWN |
| A12 | WeChat Pay SDK callback entry exists | CONFIRMED (declaration) / INFERRED (SDK) | `com.mdl668.shop.wxapi.WXPayEntryActivity`, exported, singleTop | Medium | No `<queries>` for `com.tencent.mm` → app-to-app WeChat Pay probably non-functional on API 30+; may be vestigial |
| A13 | Persistence layer | UNKNOWN | No Room/SQLite/Realm markers visible; `MANAGE_EXTERNAL_STORAGE` suggests file storage on external storage | — | Packed |
| A14 | Networking: OkHttp + Apache HttpCore + fastjson + WebView | CONFIRMED (libraries) | META-INF, `okhttp3/` resource, fastjson JAX-RS service files | High | Endpoints unknown |
| A15 | Hardware communication boundary | UNKNOWN | No serial/USB/MDB native libs; no USB host declarations; legacy `BLUETOOTH` only | — | See 05 |
| A16 | Logging/diagnostics | UNKNOWN / INFERRED | Jiagu `Configuration.ENABLE_CRASH_REPORT=true` (packer crash reporting, destination unknown); `DebugProbesKt` (coroutines debug, standard) | Low | — |
| A17 | Kiosk-style device control | INFERRED | `WRITE_SETTINGS`, `KILL_BACKGROUND_PROCESSES`, `GET_TASKS`, `RESTART_PACKAGES`, string `press_exit` | Medium | Usage unknown |

## Component diagram (observed components solid, inferred dashed)

```mermaid
flowchart TB
  subgraph APK["APK com.chinavem.zfcloud (v1.03)"]
    Stub["com.stub.StubApp<br/>360 Jiagu loader<br/>(CONFIRMED)"]
    Payload[("Encrypted DEX payload<br/>4.5 MB · real app code<br/>(NOT READABLE)")]
    Loading["LoadingActivity<br/>splash/version"]
    Index["IndexActivity<br/>full-screen WebView"]
    Scan["ScanQrcodeActivity<br/>ZBar camera scanner"]
    DL["DownloadDialog<br/>APK self-update UI"]
    WX["WXPayEntryActivity<br/>(exported)"]
    Sock["SocketService<br/>foreground, persistent"]
    Boot["BootBroadcastReceiver"]
    FP["FileProvider<br/>external root"]
    Stub -->|decrypts & loads at runtime| Payload
    Payload -.implements.-> Loading & Index & Scan & DL & WX & Sock & Boot
    Boot -->|BOOT_COMPLETED| Loading
    Loading --> Index
    Index -.JS bridge?.-> Scan
    DL -.install intent.-> FP
  end
  Cloud[("Manufacturer cloud<br/>(web UI + mgmt)<br/>INFERRED")]
  Ctl[["Machine controller board<br/>UNKNOWN link"]]
  WeChat[("WeChat Pay")]
  Index -. HTTP(S) web UI .-> Cloud
  Sock -. persistent socket .-> Cloud
  Sock -. connectedDevice? .-> Ctl
  WX -. SDK callback .-> WeChat
  DL -. download APK .-> Cloud
```

## Layering (best available view)

```mermaid
flowchart LR
  P["Presentation<br/>WebView (remote HTML/JS)<br/>+ 3 native screens"] --> B["Business logic<br/>mostly SERVER-SIDE (INFERRED)<br/>+ native glue in packed code"]
  B --> N["Networking<br/>OkHttp · HttpCore · fastjson · socket"]
  B --> H["Hardware I/O<br/>UNKNOWN"]
  B --> D["Persistence<br/>UNKNOWN (external storage likely)"]
```

## Implications for payment integration

- If A4/A7 hold, **catalog, pricing, order creation, and payment orchestration are server-side** in the manufacturer cloud. The APK would
  be a display-and-actuate terminal, and **a payment integration belongs at the cloud level, not in the APK**.
- That cannot be confirmed statically. The next evidence step is manufacturer documentation or an authorised, controlled observation (see 10).
