# Tooling Assessment (Task 3)

_Our actual blocker: the business DEX is **encrypted** by 360 Jiagu and only exists in cleartext in a running process._
_That single fact decides every tool below: **static** tools cannot help; only **authorized runtime** tools can._

| Tool | What it contributes | Addresses our blocker? | macOS Apple Silicon | Install now? | Security implications |
|---|---|---|---|---|---|
| **Vineflower** | Higher-quality Java from bytecode (better generics/lambdas) | ❌ No — needs cleartext bytecode we don't have | ✅ JVM (Java 17 present) | **No** | Local only; harmless. Just pointless here |
| **dex2jar** | DEX→JAR so JVM decompilers can run | ❌ No — same cleartext requirement | ✅ JVM | **No** | Known to choke on obfuscated/packed DEX; no benefit |
| **Androguard** | Python APK/DEX static analysis, call graphs | ❌ No for recovery — would only re-confirm 4 stub classes | ✅ pip (use isolated venv) | **No** | Local; pulls Python deps — supply-chain surface for zero gain |
| **MobSF** | Automated local static (+dynamic) analysis report | ❌ No for *recovery* — it's a report generator; static mode sees only the stub | ⚠️ Heavy (Docker/large deps); runs | **No** | Large footprint; dynamic mode needs an emulator anyway. Not a code-recovery tool |
| **Ghidra** | Native RE of `.so` | ⚠️ Only if we choose to analyze native libs. ZBar/libiconv are open-source; `libjiagu` analysis = studying the protector (out of scope) | ✅ (needs JDK; Apple Silicon OK) | **No** | Large install. Would only be justified if native analysis becomes a goal — it isn't, for DEX recovery |
| **Android emulator** (SDK AVD) | Isolated runtime to let the app self-decrypt | ✅ **Yes** — foundation of the authorized unpack path | ✅ arm64 system images | **Only with approval** (Task 2 items 1–4) | Must be offline/isolated; no production servers, no real payment creds. This is the controlled sandbox |
| **Frida** | Hook ClassLoader/DEX APIs to dump decrypted DEX at runtime | ✅ **Yes** — the direct recovery mechanism | ✅ host arm64; needs matching server in emulator | **Only with approval** | This *is* protected-code extraction → requires explicit authorization. Run only in the isolated env |
| **Android Studio debugger** | Step a debuggable build; inspect loaded classes | ⚠️ Partial — only if a debuggable/unprotected build exists; the shipped app isn't debuggable | ✅ (already present on this machine) | **No new install** | Preserve existing Flutter/Android Studio setup; do not reconfigure the SDK/JBR |
| **Android SDK debug tools** (adb, dexdump, aapt2) | Already used for pulls/dumps/inspection | ✅ supporting role (pull a dumped DEX, inspect) | ✅ present | **Already installed** | Standard; `adb` to emulator only, per the `ask` rules |

## Bottom line
- **Install nothing today.** No static tool (Vineflower, dex2jar, Androguard, MobSF, Ghidra) addresses an *encryption* blocker, so installing
  them adds dependencies and risk for zero recovery gain. This satisfies "do not install everything indiscriminately."
- The **only** tools that would move the needle are **Android emulator + Frida** (plus existing `adb`), and they are gated behind the Task 2
  authorization and isolation prerequisites. Request approval before installing either; review their dependencies at that time.
- **Flutter environment is preserved** — nothing here touches `~/development/flutter`, jenv, the Android SDK config, or the Android Studio JBR.
  A future emulator would use a separately downloaded AVD system image, not a change to the existing toolchain.
