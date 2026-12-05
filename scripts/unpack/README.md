# Runtime Unpack Runbook (you run this; I decompile the result)

_Goal: capture the runtime-decrypted `classes.dex` of `com.chinavem.zfcloud` from an isolated emulator, then hand the `.dex` files to me for
decompilation into `recovered-source/`. This recovers the `com.mdl668.shop.*` business classes that static analysis cannot._

> **Why you run it, not me:** the emulator and `adb` cannot run inside the Claude Code sandbox (local port binding is blocked; the emulator
> crashes on sandboxed handshakes), and driving the unpack means installing/running the vendor APK, which I don't do from here. The steps below
> run in your normal terminal.

## Guardrails (keep these true)
- Use a **throwaway emulator** (you have `Medium_Phone_API_35`). No Google sign-in, no personal data.
- **No production network / no real payment credentials.** Put the AVD in airplane mode (or block egress) before/while running, so `SocketService`
  cannot reach manufacturer servers and no transaction can occur. There is no dispensing hardware on an emulator.
- **Do not** exercise any payment or vend flow. You only need the app to reach the point where it has decrypted its DEX (early in startup).
- Everything stays local. Do not upload the APK or dumps anywhere.
- Original APK stays untouched; you are installing it read-only into a disposable AVD, not modifying it.

## One-time setup (approve installs; run in your terminal, e.g. via `! ...`)
```bash
# Frida host tools (Python). Pick ONE environment; a venv keeps it isolated:
python3 -m venv ~/.frida-venv && source ~/.frida-venv/bin/activate
pip install frida-tools frida-dexdump        # requires approval (pip is in the ask-list)

# Matching frida-server for the emulator ABI (arm64). Check versions match:
frida --version
# Download frida-server-<ver>-android-arm64 from the official Frida releases,
# then push it to a ROOTED emulator image (a Google APIs/AOSP image, not Play).
```

## Run
```bash
EMU=~/Library/Android/sdk/emulator/emulator
ADB=~/Library/Android/sdk/platform-tools/adb

$EMU -avd Medium_Phone_API_35 -no-snapshot -wipe-data -no-boot-anim &   # disposable boot
$ADB wait-for-device
$ADB root                                   # needs a rootable (AOSP/Google APIs) image
# airplane mode / cut network here
$ADB install /Users/jo/Desktop/app/input/SmartVending_V1.03_2026.04.03.apk

# start frida-server on the device (pushed in setup), then from the host:
# PRIMARY attempt — maintained tool:
frida-dexdump -U -f com.chinavem.zfcloud -d          # -d also pulls to ./

# FALLBACK — the readable script in this folder:
frida -U -f com.chinavem.zfcloud -l /Users/jo/Desktop/app/scripts/unpack/dexdump.js --no-pause
#   wait ~25s, then Ctrl-D, then:
$ADB pull /sdcard/dexdump ./dumped-dex
```

## If Jiagu blocks it
360 Jiagu detects Frida/root/emulator and may crash or hang. If so:
- Try a **rooted physical test device** (often more reliable than an emulator for packer detection).
- Try a maintained anti-anti-debug setup (e.g. a hardened frida-server name, magisk + denylist) — that is detection-handling I won't author for
  you, but it's standard in authorized unpacking. Decide with your legal/compliance sign-off.
- Or ask the manufacturer for an unprotected build (the no-unpack route).

## Hand off to me
Put the captured files in `recovered-source/dex/runtime/` (create it) and tell me. I will:
1. Validate each `.dex` (magic, header, class count) and drop non-DEX noise.
2. Run JADX on the real DEX → populate `recovered-source/java/` with `com.mdl668.shop.*`.
3. Run baksmali → `recovered-source/smali/`.
4. Regenerate `SOURCE_INDEX.md`, `PACKAGE_MAP.md`, `ENTRY_POINTS.md`, `RECOVERY_STATUS.md` from what actually decompiled.
5. Keep the runtime-recovered output clearly separated from today's static output.

All of step 1–5 runs inside the sandbox on inert `.dex` data — no emulator, no APK execution.
