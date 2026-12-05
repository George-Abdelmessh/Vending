# Dependency Inventory

_Date: 2026-12-05_

| Dependency | Required by skill? | Status | Version | Location | Verification |
|---|---|---|---|---|---|
| Java JDK ≥ 17 | **Required** | Pre-existing ✅ | OpenJDK 17.0.15 | jenv → Homebrew `openjdk@17` | `check-deps.sh`: `[OK] Java 17 detected` |
| jadx CLI | **Required** | **Installed** ✅ | 1.5.7 | `/opt/homebrew/bin/jadx` | `jadx --version` → 1.5.7; decompiled test JAR correctly |
| Apktool | Optional | **Installed** ✅ | 3.0.3 (smali/baksmali 3.0.9-dev) | `/opt/homebrew/bin/apktool` | `apktool --version` → 3.0.3 |
| ADB | Optional | Pre-existing ✅ | 1.0.41 (36.0.0) | `~/Library/Android/sdk/platform-tools/adb` | `adb version` |
| Android SDK Build-Tools | Useful | Pre-existing ✅ | 30.0.3 – 36.0.0 | `~/Library/Android/sdk/build-tools` | directory listing |
| bash ≥ 4 | Needed by 2 skill scripts | **Installed** ✅ | 5.3.20 | `/opt/homebrew/bin/bash` | `fingerprint.sh` and `find-api-calls.sh` run OK |
| openjdk (latest) | Brew dependency of jadx/apktool | **Installed** (keg-only) | 27.0.1.1 | `/opt/homebrew/opt/openjdk` | Not on PATH; not in `java_home -V` |
| unzip | Used by scripts | Pre-existing ✅ | Info-ZIP 6.00 | `/usr/bin/unzip` | `unzip -v` |
| jq | Useful | Pre-existing ✅ | 1.7.1-apple | `/usr/bin/jq` | `jq --version` |
| strings | Used by `fingerprint.sh` | Pre-existing ✅ | Xcode toolchain | `/usr/bin/strings` | present |
| Python 3 | Used by `recover-kotlin-names.sh`, `lookup-name.sh` | Pre-existing ✅ | 3.14.6 | miniconda | `python3 --version` |
| ripgrep | Not required by skill | Not installed (binary) | — | Claude Code built-in `rg` function only | Skill scripts use `grep`, not `rg` |
| Vineflower | Optional | **Skipped** (user choice) | — | — | `check-deps.sh`: `INSTALL_OPTIONAL:vineflower` |
| dex2jar | Optional | **Skipped** (user choice) | — | — | `check-deps.sh`: `INSTALL_OPTIONAL:dex2jar` |
| Ghidra / Frida / MCP servers | — | Not installed (out of scope) | — | — | — |

## Skill dependency check (actual output)
Run as `env -u JAVA_TOOL_OPTIONS bash …/scripts/check-deps.sh` (see note below):
```
[OK] Java 17 detected
[OK] jadx 1.5.7 detected
[MISSING] Fernflower/Vineflower not found (optional — better output on complex Java code)
[MISSING] dex2jar not found (optional — needed to use Fernflower on APK/DEX files)
[OK] apktool detected (optional)
[OK] adb detected (optional)
INSTALL_OPTIONAL:vineflower
INSTALL_OPTIONAL:dex2jar
Required dependencies OK. 2 optional dependency/ies missing.
exit=0
```

**Sandbox note:** inside the Claude Code sandbox, a network-proxy variable
`JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true` makes `java -version` print a "Picked up … IPv4" line
first, and `check-deps.sh` then misparses the Java version as **4** (false failure). Unsetting the
variable for that command fixes it; jadx does not need network access.

## Adding the optional tools later
```bash
brew install vineflower dex2jar      # both also depend on Homebrew openjdk (already present)
```
Note: Homebrew's `dex2jar` formula tracks `pxb1988/dex2jar` 2.4, whereas the skill recommends the
maintained `ThexXTURBOXx/dex2jar` fork. Decide at that point which to use.
