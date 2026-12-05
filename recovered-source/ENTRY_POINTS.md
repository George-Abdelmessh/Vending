# Entry Points

Entry points as **declared** in the recovered manifest. The declarations are recovered; the **method bodies are NOT RECOVERED** (encrypted).
This file tells a manual reviewer where execution starts and which class to look for once the payload is unpacked.

| Trigger | Component | Exported | Recovered | Where to look after unpacking |
|---|---|---|---|---|
| App process start | `com.stub.StubApp` (real `<application>`) | — | ✅ stub (`java/com/stub/StubApp.java`) | `attachBaseContext`/`onCreate` install the real Application, whose name is in the decrypted DEX |
| Launch (MAIN/LAUNCHER) | `com.mdl668.shop.activity.LoadingActivity` | ✅ true | ❌ | `onCreate` → init, permissions, version check, then start `IndexActivity` |
| Main UI | `com.mdl668.shop.activity.IndexActivity` | false | ❌ | `WebView` setup: `loadUrl`, `WebSettings`, `addJavascriptInterface` (the native↔web bridge) |
| Camera scan | `com.mdl668.shop.activity.ScanQrcodeActivity` | false | ❌ | ZBar callback; who starts it and what it scans |
| Boot | `com.mdl668.shop.broadcast.BootBroadcastReceiver` (`BOOT_COMPLETED`, priority max) | ✅ true | ❌ | `onReceive` → likely starts `SocketService` / `LoadingActivity` |
| Background service | `com.mdl668.shop.service.SocketService` (FGS `dataSync\|mediaPlayback\|location\|connectedDevice`, `stopWithTask=false`) | false | ❌ | socket connect/reconnect, message handling, vend-command path |
| WeChat Pay result | `com.mdl668.shop.wxapi.WXPayEntryActivity` (`singleTop`) | ✅ true | ❌ | `onResp` — whether a client-side pay result is trusted (payment-integrity concern) |
| Self-update | `com.mdl668.shop.dialog.DownloadDialog` | false | ❌ | download + `REQUEST_INSTALL_PACKAGES` install via FileProvider |
| AndroidX init | `androidx.startup.InitializationProvider` | false | library | emoji2 + ProcessLifecycle initializers |
| File sharing | `androidx.core.content.FileProvider` (authority `com.chinavem.zfcloud.fileprovider`) | false | library | serves `<external-path path=".">` |

## Execution order (observed from declarations)
```
boot ──► BootBroadcastReceiver ─┐
                                 ├─► (StubApp installs real app) ─► LoadingActivity ─► IndexActivity (WebView)
first launch ────────────────────┘                                                  └─► ScanQrcodeActivity
                                                                   SocketService (foreground, persistent)
                                                                   WXPayEntryActivity (on WeChat callback)
                                                                   DownloadDialog (on update)
```
Only `StubApp` is readable today; every arrow past it lands in encrypted code.
