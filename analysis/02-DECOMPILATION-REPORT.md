# 02 — Static Decompilation Report

_Date: 2026-12-05_

## Commands (all read-only with respect to the input APK)

| Step | Command | Output | Exit |
|---|---|---|---|
| jadx (via skill) | `bash …/scripts/decompile.sh -o decompiled/smartvending input/…apk` → `jadx -d decompiled/smartvending --show-bad-code …` | `decompiled/smartvending/` (13 MB, 761 resource files, 6 Java files) | 0 |
| apktool decode | `apktool d -f -p .jadx/apktool-framework -o decompiled/smartvending-apktool input/…apk` | `decompiled/smartvending-apktool/` (13 MB) | 0 |
| Logs | `analysis/tmp/jadx-run.txt`, `analysis/tmp/apktool-run.txt` (gitignored) | | |

Project-local jadx config/cache/tmp (`.jadx/`) and a project-local apktool framework dir (`.jadx/apktool-framework`) were used. Nothing was built, signed, or installed.

## Status: **COMPLETED: tool runs succeeded. Application code recovery: BLOCKED (packed).**

| Item | Result |
|---|---|
| Java files recovered | **6**: `com/stub/StubApp.java` (402 lines, packer stub), `com/tianyu/util/{a,DtcLoader,Configuration}.java` (packer helpers), `com/chinavem/zfcloud/R.java` (resource IDs), `kotlin/coroutines/jvm/internal/DebugProbesKt.java` |
| Application classes recovered | **0** of the `com.mdl668.shop.*` classes named in the manifest |
| jadx warnings | 6 `JADX WARN` markers, all in `StubApp.java` (control-flow in the packer stub) |
| Failed classes | None reported; there were only 4 class definitions to decompile |
| apktool warnings | 19× `Could not decode file, replacing by NULL value: res/XX.9.png` (shortened 9-patch PNGs; cosmetic only) |
| Manifest | Fully decoded (`decompiled/smartvending-apktool/AndroidManifest.xml`) |
| Resources | Fully decoded with logical names (layouts, values, xml) |
| Smali | 4 files (the same stub classes) |

## Why the code is not recoverable

1. `AndroidManifest.xml` sets `android:name="com.stub.StubApp"`, the 360 Jiagu loader.
2. `classes.dex` header declares its data section ending at byte 15,504, but the file is 4,545,224 bytes. The **remaining 4,529,720 bytes
   (99.7%)** are an appended opaque blob.
3. `StubApp` declares many `native` methods (`interface5…interface99`, `n01…`, `mark`, …) and loads `libjiagu` from `assets/`. The
   original DEX is decrypted and loaded **in memory at runtime**.
4. Every application and library class (AndroidX, OkHttp, fastjson, Kotlin, `com.mdl668.shop.*`) resides only in the encrypted payload.

**Deliberately not attempted:** unpacking or decrypting the payload, whether by reversing `libjiagu` or by running the app on a device and
dumping memory. Either would circumvent a technical protection measure, require executing or installing the vendor app, or both. That is
outside this session's read-only scope and the "do not bypass" rules. See BLOCKER B-01 in `architecture/INTEGRATION_BLOCKERS.md`.

## Limitations

| Limitation | Effect |
|---|---|
| Packing (360 Jiagu) | No business, payment, networking, persistence, or hardware code visible. Endpoints, JS bridges, payment-state handling, and hardware protocol are **UNKNOWN** |
| Native code | `libjiagu*.so` not analysed (packer runtime, out of scope). `libzbarjni.so`/`libiconv.so` are open-source components, identified by JNI exports only |
| Obfuscation | Unknown inside the payload. Resource file paths are shortened, but apktool restores logical names |
| Missing dependencies | Optional Vineflower/dex2jar not installed. **Irrelevant here:** no engine can decompile encrypted bytes |
| Unresolved components | `LoadingActivity`, `IndexActivity`, `ScanQrcodeActivity`, `DownloadDialog`, `WXPayEntryActivity`, `SocketService`, `BootBroadcastReceiver`: names and manifest attributes known, implementations absent |
| Baseline profile | Present but index-based (v010); does not yield class names |
| Buildability | The output is **not a buildable project** and must not be treated as source code |

## What remains reliable

The manifest (components, permissions, exported flags, service types), resources (layouts, strings, network security config, file-provider
paths), library version metadata in `META-INF/`, native library inventory, and signing metadata. Phases 3–7 rely on these and mark everything
else UNKNOWN or INFERRED.

## Integrity

Original APK SHA-256 after this phase: `c82a573186d73f6f9547e96cb1625fc4791e8628464ffa4454c5091bff70acd1` ✅ unchanged.
