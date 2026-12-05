# Package Map

Legend: ✅ recovered · ⚠️ stub/partial · ❌ NOT RECOVERED (encrypted payload)

```
com.stub
  └── StubApp ...................... ✅ 360 Jiagu Application loader (java + smali)
com.tianyu.util
  ├── a ............................ ✅ string-deobfuscation helper
  ├── DtcLoader .................... ✅ native-lib loader (libjgdtc, not shipped)
  └── Configuration ................ ✅ packer flags
com.chinavem.zfcloud
  └── R ............................ ✅ resource IDs (generated; not logic)
kotlin.coroutines.jvm.internal
  └── DebugProbesKt ................ ✅ coroutines debug shim (library glue)

com.mdl668.shop .................... ❌ ENTIRE APPLICATION — encrypted
  ├── activity
  │   ├── LoadingActivity .......... ❌ (manifest launcher)
  │   ├── IndexActivity ............ ❌ (WebView host)
  │   └── ScanQrcodeActivity ....... ❌ (ZBar scanner)
  ├── dialog
  │   └── DownloadDialog ........... ❌ (self-update)
  ├── wxapi
  │   └── WXPayEntryActivity ....... ❌ (WeChat Pay callback)
  ├── service
  │   └── SocketService ............ ❌ (persistent connection)
  ├── broadcast
  │   └── BootBroadcastReceiver .... ❌ (boot auto-start)
  └── (networking / product / order / payment / hardware / persistence) ... ❌ names unknown

Third-party libraries (all ❌, inside payload; versions known from META-INF):
  androidx.* · com.google.android.material · kotlinx.coroutines
  okhttp3 · org.apache.http (HttpCore 4.4.4) · com.alibaba.fastjson
  cn.bingoogolapple.qrcode (BGAQRCode) · pub.devrel.easypermissions
  com.tencent.* (WeChat OpenSDK, inferred)
```

## Notes
- The sub-package names under `com.mdl668.shop` (`activity`, `dialog`, `wxapi`, `service`, `broadcast`) are **known from the manifest**, so the
  skeleton above is evidence-based, not guessed. Class names **beyond** those in the manifest are unknown.
- `com.chinavem.zfcloud` contributes only `R` and the generated `BuildConfig`/provider authorities; the brand package holds no recovered logic.
- No file here was hand-written to fill a ❌. Gaps are left as gaps.
