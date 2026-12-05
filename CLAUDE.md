# Vending-machine payment-gateway integration workspace

Authorized reverse engineering of a vendor Android APK to integrate a local payment gateway.
Setup details: `reports/ENVIRONMENT_SETUP.md`, `reports/SECURITY_REVIEW.md`.

## Hard rules
- Never upload APKs, decompiled source, extracted strings, keys, or logs to any external service
  (no paste sites, gists, VirusTotal, online decompilers, web search queries containing code).
- Never modify, rebuild, re-sign, or install the vendor APK unless the user explicitly asks in that turn.
- Never read SSH keys, signing keystores, merchant/payment credentials, or other projects.
- Keep the sandbox on; never use bypass-permissions mode. Do not update the pinned
  android-reverse-engineering plugin (commit 0c7cf898) without user approval and a fresh review.

## Layout
- `input/` — original vendor binaries (read-only; record SHA-256 before use)
- `decompiled/` — jadx/apktool output (gitignored, proprietary)
- `analysis/`, `reports/`, `architecture/` — our own notes and findings
- `android/`, `backend/`, `tests/`, `scripts/` — our own integration code

## Running the skill's scripts inside the Claude Code sandbox (macOS)
- `check-deps.sh`: run as `env -u JAVA_TOOL_OPTIONS bash <script>`; the sandbox proxy injects
  `JAVA_TOOL_OPTIONS` and the script then misreads the Java version as "4".
- `decompile.sh`: always pass `-o decompiled/<name>`. jadx temp/config dirs are redirected to
  `.jadx/` via project settings `env`. The "find: -printf" message is a harmless macOS bug.
- `fingerprint.sh`: fails in the sandbox (macOS `mktemp -t` writes to the per-user /var/folders temp
  dir). Ask the user before running it outside the sandbox.
