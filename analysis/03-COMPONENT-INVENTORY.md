# 03 — Component Inventory

_Source: `decompiled/smartvending-apktool/AndroidManifest.xml` (CONFIRMED). Implementations of all `com.mdl668.shop.*` classes are in the encrypted payload (UNKNOWN)._

| # | Type | Class | Exported | Notable attributes | Layout / resources | Purpose | Class |
|---|---|---|---|---|---|---|---|
| 1 | Application | `com.stub.StubApp` | — | `allowBackup=true`, `networkSecurityConfig=@xml/network_config`, `appComponentFactory=androidx.core.app.CoreComponentFactory` | — | 360 Jiagu loader; hands off to real Application | CONFIRMED |
| 2 | Activity | `com.mdl668.shop.activity.LoadingActivity` | **true** (launcher) | MAIN/LAUNCHER; `configChanges=keyboardHidden\|orientation\|screenSize` | `activity_loading` (logo images, `#version`) | Splash; likely version check / init | CONFIRMED / INFERRED |
| 3 | Activity | `com.mdl668.shop.activity.IndexActivity` | false | — | `activity_index` (`WebView#webView`, `ImageView#helpBtn` gone) | Main vending UI container | CONFIRMED |
| 4 | Activity | `com.mdl668.shop.activity.ScanQrcodeActivity` | false | — | `activity_scanqrcode` (`ZBarView#zbarview`) | Camera QR/barcode scan | CONFIRMED |
| 5 | Activity (dialog) | `com.mdl668.shop.dialog.DownloadDialog` | false | theme `ActivityDialogStyle` | `dialog_download` (`ProgressBar`, `#progressText`) | APK update download progress | INFERRED (strong) |
| 6 | Activity | `com.mdl668.shop.wxapi.WXPayEntryActivity` | **true** | `launchMode=singleTop` | — | WeChat Pay SDK result callback | INFERRED |
| 7 | Service | `com.mdl668.shop.service.SocketService` | false | `stopWithTask=false`; FGS types `dataSync\|mediaPlayback\|location\|connectedDevice` | strings `background_service_*` | Persistent connection (cloud and/or device) | INFERRED |
| 8 | Receiver | `com.mdl668.shop.broadcast.BootBroadcastReceiver` | **true** | `BOOT_COMPLETED`, priority 2147483647 | — | Auto-start after reboot | CONFIRMED (decl.) |
| 9 | Provider | `androidx.core.content.FileProvider` | false | authority `com.chinavem.zfcloud.fileprovider`; `grantUriPermissions=true`; paths `<external-path path=".">` | `xml/file_paths` | Share files (APK installer) | CONFIRMED |
| 10 | Provider | `androidx.startup.InitializationProvider` | false | EmojiCompat, ProcessLifecycle initializers | — | AndroidX startup | CONFIRMED |
| 11 | Activity | `pub.devrel.easypermissions.AppSettingsDialogHolderActivity` | false | — | — | Runtime permission UX | CONFIRMED |
| 12 | Dialog layouts (no component) | — | — | — | `dialog_loading`, `dialog_request_permission` | Loading spinner; background-permission prompt | CONFIRMED |

## Exposure summary

- **Exported:** `LoadingActivity` (normal for a launcher), `WXPayEntryActivity` (required by WeChat SDK; a payment-trust concern, see SEC-07),
  `BootBroadcastReceiver` (`BOOT_COMPLETED` is a protected broadcast, so low risk).
- **No exported Services or ContentProviders.** No intent filters for custom actions, deep links, or AIDL. → **No documented or observable
  inter-app integration surface exists in this APK** (relevant to approach D).

## Components *not* present (relevant absences)

USB device-attached receivers, accessibility services, device-admin receivers, `HostApduService` (NFC payment), payment-terminal intent filters,
exported bound services, custom permissions for third-party access.
