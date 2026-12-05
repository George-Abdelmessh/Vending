# 04 — Feature Inventory

Legend: **CONFIRMED** = directly in inspected artifacts · **INFERRED** = indirect evidence · **UNKNOWN** = no evidence (code packed)

| Feature | Status | Evidence | Confidence | Limitation |
|---|---|---|---|---|
| Product selection | INFERRED (web UI) | `IndexActivity` WebView is the only content screen | Medium | No product strings/layouts |
| Product catalog | INFERRED (server-side) | No catalog assets, DB, or strings in APK | Medium | Could be cached in packed code |
| Pricing | INFERRED (server-side) | Same as above | Medium | — |
| Inventory / stock | UNKNOWN | — | — | — |
| Order creation | INFERRED (server-side) | Architecture inference | Low–Medium | — |
| Shopping cart (multi-item) | UNKNOWN | — | — | — |
| Payment: QR displayed to customer (scan-to-pay) | INFERRED | Typical for WebView vending clients; no card-reader/terminal evidence | Low–Medium | — |
| Payment: camera scans customer's payment code | UNKNOWN (possible) | `ScanQrcodeActivity` + ZBar + `CAMERA` | Low | Scanner purpose unknown |
| Payment: WeChat Pay app-to-app | INFERRED (vestigial) | `WXPayEntryActivity` but no `<queries>` for `com.tencent.mm` | Low | — |
| Payment: cash / coin / bill acceptor | UNKNOWN | No MDB/serial evidence | — | Could be controller-side |
| Payment: card / NFC / external terminal | UNKNOWN (no evidence) | No NFC permission, no HCE, no terminal SDK | Medium (absence) | Payload could hide SDK |
| Payment status presentation | INFERRED (web UI) | — | Low | — |
| Transaction cancellation / timeout | UNKNOWN | — | — | — |
| Refunds | UNKNOWN | — | — | — |
| Product delivery (dispense) | UNKNOWN mechanism | Link to controller not identified (see 05) | — | — |
| Delivery confirmation | UNKNOWN | — | — | — |
| Failure handling | UNKNOWN | — | — | — |
| Machine status reporting | INFERRED | `SocketService` + "real-time status" in background-permission text | Medium | — |
| Remote management | INFERRED | Persistent socket service; boot auto-start; self-update | Medium | — |
| Administrative functions | UNKNOWN (no native admin UI) | Only 3 functional activities | Medium (absence) | Hidden web routes possible |
| Device binding / provisioning via QR | UNKNOWN (plausible) | `ScanQrcodeActivity` | Low | — |
| App self-update | CONFIRMED (strong inference) | `DownloadDialog`, `check_new_version`, `download_in_progress`, `REQUEST_INSTALL_PACKAGES`, FileProvider | High | Source & integrity checks unknown |
| Boot auto-start | CONFIRMED (declaration) | `BootBroadcastReceiver` | High | — |
| Background keep-alive / battery-optimisation prompt | CONFIRMED | strings `background_perms_*`, `dialog_request_permission` layout | High | — |
| Media playback (ads/attract loop) | INFERRED | FGS type `mediaPlayback`; Jiagu hooks `MediaPlayer`/`SoundPool` | Low | — |
| Location reporting | INFERRED | `ACCESS_FINE_LOCATION`, FGS type `location` | Medium | — |
| Device identity via phone state | INFERRED | `READ_PHONE_STATE` | Medium | — |
| Offline sales | UNKNOWN (likely unsupported) | No local UI assets | Low | — |
| Network recovery | INFERRED | Keep-alive design | Low | — |
| Restart recovery of in-flight transactions | UNKNOWN | — | — | — |
| Kiosk lockdown | INFERRED | `WRITE_SETTINGS`, `KILL_BACKGROUND_PROCESSES`, `GET_TASKS`, `press_exit` string | Low | — |
| Multi-language UI | INFERRED | `zh-CN` default + `en` app strings | Medium | Web UI languages unknown |
