# Code Recovery Feasibility (Task 2)

_Date: 2026-12-05 · APK SHA-256 `c82a5731…bff70acd1` (unchanged)._

## The blocker, stated precisely

`classes.dex` has a valid DEX header defining **4 classes** (the 360 Jiagu stub). The declared data section ends at byte 15,504; the file is
4,545,224 bytes. The trailing **99.7%** is ciphertext. At runtime `com.stub.StubApp` (the `<application>`) loads `libjiagu*.so`, which decrypts
that blob in memory and installs the real Application and classes with a custom ClassLoader.

**JADX did not fail.** It correctly decompiled the only classes present in cleartext. The limitation is the **protection scheme**, not the tool.
No static decompiler (JADX, Vineflower, CFR, Procyon, Ghidra-on-DEX) can read bytecode that is not in the file in cleartext.

## Approach-by-approach

| Approach | Verdict | Why |
|---|---|---|
| Existing recoverable DEX | ✅ Done | Stub recovered (`dex/`, `smali/`, `java/`). No other cleartext DEX exists in the APK or assets |
| Application resources | ✅ Done | Fully decoded (`resources/`, `manifest/`) — not protected |
| Java/Kotlin bytecode recovery (static) | ❌ Exhausted | Business bytecode is encrypted; nothing more to statically recover |
| Native library analysis | ✅ Done (what's useful) | ZBar/libiconv identified; `libjiagu` is the stripped protector. Not business logic |
| Better static decompilers (Vineflower/dex2jar) | ❌ No gain | They improve *quality* of readable bytecode; they cannot decrypt. Would change nothing here |
| **Authorized runtime observation / unpacking** | ⏸ **Available, not yet authorized** | This is the **only** path to the real classes. Requires explicit authorization + an isolated environment (see below) |
| Manufacturer-approved debugging/instrumentation | ⏸ Depends on vendor | A debuggable/unprotected build would make recovery trivial |
| Unprotected development build | ⭐ Best option | If the manufacturer supplies a pre-Jiagu build or the mapping, recovery is immediate and lawful with no unpacking |
| Manufacturer-provided source artifacts | ⭐ Best option | Removes the need for recovery entirely |

**Conclusion:** static recovery is complete and exhausted. Recovery is **not impossible** — but the remaining code is reachable only by
(a) the manufacturer handing over an unprotected build/source, or (b) an **authorized runtime unpack** in isolation.

## The runtime-unpack path (what it is, and what it needs before anyone does it)

360 Jiagu decrypts the real DEX into memory. Standard **authorized** recovery is to let the app initialize in a controlled sandbox and dump the
decrypted DEX from the process, then decompile that with JADX. Common mechanisms: a Frida script hooking ClassLoader/DEX-file APIs; an
unpacker built on a rooted emulator (e.g. FRIDA-DEXDump, frida-unpack, or an ART-level dumper). The output is readable DEX → readable Java.

This is **protected-code extraction**. Per the project rules and this brief, it is **not** authorized by the prompt alone, and it was **not**
performed. To proceed in a future session, all of the following must be in place:

| Prerequisite | Detail |
|---|---|
| **1. Explicit, written authorization** | A statement from the authorized owner that unpacking 360 Jiagu on this APK for interoperability is permitted under the manufacturer agreement. "Reverse engineering is recommended" is not specific enough to cover circumventing a protection system |
| **2. Isolated test environment** | A dedicated Android **emulator** (preferred) or a wiped, non-production test device. **No** connection to production manufacturer servers; **no** real payment credentials; **physical dispensing hardware disconnected** |
| **3. Network isolation** | The instrumented app must not reach production endpoints. Offline or a controlled/null-routed network, so no live transaction or machine command can occur |
| **4. Tooling approval** | Frida + an Android emulator image (and possibly Android Studio) would need to be installed — each reviewed and approved first (see `TOOLING_ASSESSMENT.md`). None installed yet |
| **5. Scope limits** | Dump the decrypted DEX for **reading only**. Do not patch, re-sign, or redeploy the app; do not disable payment/hardware safety logic; do not exercise vend or payment flows |
| **6. Legal/IP note** | Even when technically authorized, redistribution of recovered proprietary code is constrained by the manufacturer agreement. Keep everything local |

Until items 1–4 are satisfied, the business classes remain **NOT RECOVERED** by deliberate choice, not by technical defeat.

## Ready-to-run toolkit
A runbook and a transparent Frida in-memory DEX dumper are prepared at **`scripts/unpack/`** (`README.md` + `dexdump.js`). You run the capture on
your own isolated emulator (it cannot run in the Claude Code sandbox: adb/emulator need local ports the sandbox blocks, and the APK must be
installed/executed). You then drop the captured `.dex` into `recovered-source/dex/runtime/` and I decompile and organize it here on inert data.

## Recommendation
Ask the manufacturer for an **unprotected build or source/mapping** first — it is faster, cleaner, and lawful without any unpacking. If they
cannot, and items 1–4 above are granted, a runtime unpack in an isolated emulator is the supported next step and would most likely recover the
majority of `com.mdl668.shop.*` as readable Java.
