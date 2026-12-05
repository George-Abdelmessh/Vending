# Recovery Status

_APK SHA-256 `c82a5731…bff70acd1` (unchanged). Date 2026-12-05._

The brief asked to distinguish five categories. Here is exactly what fell into each.

## 1. Successfully recovered original bytecode
- `dex/classes.dex` — the real DEX **container** from the APK. Its header defines only **4 classes** (the 360 Jiagu stub).
- `smali/` — baksmali disassembly of those 4 classes (`com.stub.StubApp`, `com.tianyu.util.{a, Configuration, DtcLoader}`).
- This is genuine, faithful bytecode for the stub. **It is not the application's business bytecode** — that is encrypted (category 5).

## 2. Decompiled Java / Kotlin representations
- `java/com/stub/StubApp.java` — the packer loader (has 6 `JADX WARN` control-flow markers; preserved as-is, not corrected).
- `java/com/tianyu/util/a.java` — string-deobfuscation helper used by the stub.
- `java/com/tianyu/util/DtcLoader.java`, `Configuration.java` — packer helpers.
- `java/com/chinavem/zfcloud/R.java` — resource-ID constants (not logic).
- `java/kotlin/coroutines/jvm/internal/DebugProbesKt.java` — a standard kotlinx-coroutines debug shim pulled in by the stub.
- **No Kotlin source** was recovered (see `kotlin/NOT_RECOVERED.md`).

## 3. Recovered application resources
- `resources/res/` — **563 files**: all layouts, drawables, values (strings in 87 locales), colors, styles, animations.
- `resources/res/xml/network_config.xml`, `file_paths.xml` — network-security and FileProvider config.
- `manifest/AndroidManifest.xml` — fully decoded: components, permissions, exported flags, service types.
- `dependencies/COMPILED_DEPENDENCIES.txt` — 45 library versions from `META-INF`.
- **Complete.** Resources are not protected by the packer.

## 4. Native library analysis output
- `native/libzbarjni.symbols.txt` — 47 JNI exports across all 5 ABIs; identified as open-source **ZBar** (`net.sourceforge.zbar`).
- `native/libiconv.symbols.txt` — open-source **GNU libiconv**; ZBar dependency.
- `native/README.md` — notes on `assets/libjiagu*.so` (the packer runtime: fully stripped, **0 exported symbols**, dynamic JNI registration).
- These `.so` files are **not the application's business logic**; the business logic is DEX, not native.

## 5. Unavailable protected application code (NOT RECOVERED)
Everything in `com.mdl668.shop.*` and every bundled third-party library (AndroidX, OkHttp, fastjson, Kotlin runtime): the classes named in
the manifest — `LoadingActivity`, `IndexActivity`, `ScanQrcodeActivity`, `DownloadDialog`, `WXPayEntryActivity`, `SocketService`,
`BootBroadcastReceiver` — and all WebView, networking, product/order, payment, hardware, update, and persistence code.

**Blocker:** these classes exist only inside the encrypted 360 Jiagu payload (4,529,720 of 4,545,224 bytes of `classes.dex`,
decrypted in memory at runtime by `libjiagu`). Recovering them requires **runtime observation / unpacking** in an authorized isolated
environment — an activity that is outside this session's read-only scope and was **not** authorized here. See
`documentation/CODE_RECOVERY_FEASIBILITY.md` for the exact method, prerequisites, and the authorization needed.

## Runtime-recovery pipeline (ready; awaiting input)
A tested processing pipeline is in place at `scripts/process-dex/` (`process-dex.sh` + `inspect_dex.py`). When authorized, readable DEX is
placed in `recovered-source/dex/runtime/`, one `process-dex.sh` run will: hash + validate + dedupe the DEX, list packages and class counts,
JADX-decompile, split **manufacturer** classes (`com.mdl668.*`, `com.chinavem.*`) into `recovered-source/app-src/java/`, route third-party and
stub classes to `dependencies/`, record decompile errors, and regenerate `app-src/SOURCE_INDEX_GENERATED.md`. It was self-tested on the stub DEX
and correctly produced **zero** business classes from it. Today `dex/runtime/` is empty, so `app-src/` is not yet populated — category 5 below is
unchanged. See `scripts/process-dex/README.md` and `documentation/CODE_RECOVERY_FEASIBILITY.md`.

## Honest headline
A faithful copy of **the recoverable shell and all resources** has been delivered. **The manufacturer's application logic has not been
recovered** and cannot be, from the static file alone, without crossing the protection boundary. This is a limitation of the commercial
protector, not of JADX.
