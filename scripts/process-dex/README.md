# DEX Processing Pipeline

Turns **legitimately obtained, runtime-decrypted DEX files** into readable, package-organized source for manual inspection.
It never unpacks, decrypts, runs, or installs anything — it only processes `.dex` files that are already present.

## Files
- `inspect_dex.py` — offline, stdlib-only DEX validator/inspector (SHA-256, header/magic/endian validation, adler32 + sha1 integrity, defined-class extraction, package list, manufacturer/protection/third-party classification). Run with `python3 -I` (input treated as untrusted).
- `process-dex.sh` — orchestrator implementing all 12 required steps.

## Usage
```bash
# 1. Place authorized runtime-dumped DEX files here:
#      recovered-source/dex/runtime/*.dex
# 2. Run:
scripts/process-dex/process-dex.sh
#    (optional: process-dex.sh <INPUT_DIR> <OUT_ROOT> for testing elsewhere)
```

Outputs:
| Path | Contents |
|---|---|
| `recovered-source/dex/runtime/_preserved/` | Immutable copy of each input DEX + `.sha256` sidecar (step 9) |
| `recovered-source/dex/runtime/_reports/MANIFEST.json` | Hashes, validation, duplicates, packages, class counts (steps 2–6) |
| `recovered-source/dex/runtime/_reports/decompile-errors.log` | JADX/baksmali warnings and errors (step 11) |
| `recovered-source/app-src/java/` | **Manufacturer** classes (`com.mdl668.*`, `com.chinavem.*`) — primary workspace (steps 7, 10) |
| `recovered-source/app-src/smali/` | Manufacturer smali, if a `baksmali` CLI is on PATH (step 8) |
| `recovered-source/dependencies/third-party-src/` | Library classes, kept out of the primary index (step 10) |
| `recovered-source/dependencies/protection-stub-src/` | 360 Jiagu stub classes (`com.stub`, `com.tianyu`) |
| `recovered-source/app-src/SOURCE_INDEX_GENERATED.md` | Links to manufacturer classes only (step 12) |

The script is **idempotent**, dedupes by SHA-256, preserves originals, records errors, and **never presents the protection stub as business code** (stub classes are routed to `protection-stub-src/`, not `app-src/`).

## Verified
Self-tested end-to-end on the one DEX we have (the stub `classes.dex`): discovered → hashed → validated (adler32 OK; sha1 mismatch correctly reported as a non-fatal warning, as expected for a packed/carved DEX) → 4 classes classified as protection, 0 manufacturer → JADX decompiled → index generated. It therefore correctly produced **no false business code** from the stub. Smali degraded cleanly (no `baksmali` installed). Run in a scratch dir; no real outputs were polluted.

## Task 3 — where the readable DEX must come from
This pipeline needs **readable** DEX as input. For this packed app that means one of:
1. **Manufacturer-provided unprotected / debuggable build** — best: clean, lawful, no unpacking. Feed its `classes*.dex` straight in.
2. **Manufacturer-provided DEX files** — same: drop in `runtime/`.
3. **Original Android project source** — removes the need for this pipeline entirely.
4. **Authorized runtime dump** of the shipped app in an isolated environment (`scripts/unpack/`). Requires explicit authorization to unpack 360 Jiagu, a rootable isolated device/emulator, and network/payment/hardware isolation.

Until one of these supplies readable DEX, `com.mdl668.shop` stays **NOT RECOVERED**. The pipeline is ready and waiting; the blocker is strictly the *input*, not the processing.

## Task 2 — test-environment readiness (verified 2026-12-05)
| Item | Status |
|---|---|
| ADB | ✅ present (1.0.41). ❌ cannot run **inside the Claude Code sandbox** (local port 5037 bind blocked) — run in your own terminal |
| Emulator binary | ✅ present. ❌ crashes inside the sandbox (port/file handshake denied) — run outside |
| AVDs | `Medium_Phone_API_35` (API 35), `Pixel_9_Pro_XL` (API 36) — both **arm64-v8a**, matching the APK's native libs ✅ |
| **Rootability** | ⚠️ **Both AVDs use `google_apis_playstore` images → `adb root` is blocked.** Frida-server needs root. **You must add a rootable `google_apis` (non-Play) or AOSP arm64 image** for the unpack, or use a rooted physical test device |
| JADX / Python | ✅ ready for processing |
| baksmali | ❌ not installed — smali step skips gracefully; install a `baksmali` CLI (approval required) to enable |

**Do not** weaken the sandbox, modify Flutter config, or root the physical vending machine. The isolated test target must have production manufacturer services, payment systems, and dispensing hardware inaccessible (emulator in airplane mode / egress blocked; no real credentials; no payment or vend flows exercised).

## Security
No network. Writes only under the project. Input DEX is parsed as untrusted data (`python3 -I`, no `import` from the data dir). No credentials are read or emitted. Originals are copied, never modified. The original APK and the pinned skill are untouched.
