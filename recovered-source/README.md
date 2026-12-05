# Recovered Source — SmartVending 1.03 (`com.chinavem.zfcloud`)

_Assembled 2026-12-05 from the original APK `input/SmartVending_V1.03_2026.04.03.apk`
(SHA-256 `c82a573186d73f6f9547e96cb1625fc4791e8628464ffa4454c5091bff70acd1`, verified unchanged)._

## Read this first

This app is protected by **Qihoo 360 Jiagu**. About **99.7% of `classes.dex` is an encrypted payload** that is only
decrypted in memory at runtime. Static tools (JADX, apktool, Vineflower, dex2jar, Ghidra, Androguard, MobSF) **cannot**
recover the original `com.mdl668.shop.*` business classes from the file on disk — not because the tools failed, but because
the bytecode is not present in cleartext. See `RECOVERY_STATUS.md` and `documentation/CODE_RECOVERY_FEASIBILITY.md`.

**What this tree contains is everything recoverable without circumventing that protection.** The business logic
(activities, WebView glue, networking, services, payment, hardware) is **NOT RECOVERED** and is marked as such throughout.

## Directory layout

| Dir | Contents | Recovered? |
|---|---|---|
| `java/` | JADX-decompiled Java of the recoverable classes (packer stub, `R`, one Kotlin coroutine debug helper) | ✅ 6 files (stub only) |
| `smali/` | Apktool/baksmali smali of the same recoverable classes | ✅ 4 files (stub only) |
| `kotlin/` | — | ❌ see `kotlin/NOT_RECOVERED.md` |
| `dex/` | The raw `classes.dex` container (stub header + opaque payload) | ⚠️ container only; payload encrypted |
| `native/` | Static ELF symbol analysis of the shipped `.so` libraries | ✅ analysis (not business logic) |
| `resources/` | Fully decoded resources (`res/`, `apktool.yml`) | ✅ complete |
| `manifest/` | Decoded `AndroidManifest.xml` | ✅ complete |
| `assets/` | Small decoded assets + inventory of the packer blobs | ✅ (packer `.so` inventoried, not duplicated) |
| `dependencies/` | Compiled-in library versions from `META-INF/*.version` | ✅ metadata only |
| `documentation/` | Feasibility and tooling assessments | — |
| `app-src/` | **Populated by the pipeline** from authorized runtime DEX: `java/` (manufacturer classes), `smali/`, generated index | ⏳ empty until DEX supplied |
| `dex/runtime/` | Drop authorized runtime-dumped `.dex` here, then run `scripts/process-dex/process-dex.sh` | input slot |

**To recover the business code** (`com.mdl668.shop`): capture an authorized runtime DEX dump (`scripts/unpack/`), drop the `.dex` into
`dex/runtime/`, and run `scripts/process-dex/process-dex.sh`. It decompiles and organizes everything into `app-src/`. See
`documentation/CODE_RECOVERY_FEASIBILITY.md` and `scripts/process-dex/README.md`.

## The five index files (Task 6)

- `SOURCE_INDEX.md` — every recovered file, its responsibility, and a link.
- `RECOVERY_STATUS.md` — the four recovery tiers and exactly what landed in each.
- `PACKAGE_MAP.md` — packages present vs. expected-but-encrypted.
- `ENTRY_POINTS.md` — launch, boot, service, payment, and WebView entry points (declarations recovered; bodies not).

## Opening for manual review

Open the `recovered-source/` folder in VS Code. The decompiled Java is in `java/`; smali in `smali/`. Note that
`dex/classes.dex` opened in a DEX viewer will show only 4 class definitions — this is expected (the stub), not an error.

## Provenance / separation

Original decompiler output is kept untouched under `../decompiled/` (JADX: `decompiled/smartvending/`,
apktool: `decompiled/smartvending-apktool/`). This `recovered-source/` tree is a **copy** organized for reading.
Nothing here was hand-edited or reconstructed; no class was fabricated.
