# Environment Setup

_Date: 2026-12-05 · Workspace: `/Users/jo/Desktop/app`_

## Detected environment

| Item | Value |
|---|---|
| macOS | 26.0.1 (build 25A362) |
| CPU | Apple Silicon (`arm64`) |
| Login shell | `/bin/zsh` |
| Homebrew | 7.0.19 at `/opt/homebrew` |
| Git | 2.50.1 (Apple Git-155) |
| Claude Code | 2.1.332 (`/opt/homebrew/bin/claude`) |
| Java on PATH | OpenJDK 17.0.15 (Homebrew `openjdk@17`) via jenv shims |
| `JAVA_HOME` | `/Users/jo/.jenv/versions/17.0.15` (jenv global = 17.0.15) |
| `java_home -V` | 17.0.15 (arm64, Homebrew), 1.8.0_392 (x86_64, OpenLogic) |
| Android Studio JBR | OpenJDK 21.0.7 at `/Applications/Android Studio.app/Contents/jbr` |
| Flutter | 3.44.7 stable, Dart 3.12.2, at `~/development/flutter` |
| Flutter's JDK | Android Studio JBR 21.0.7 (no `jdk-dir` override) |
| Android SDK | `~/Library/Android/sdk` (`ANDROID_HOME` set), platform android-36 |
| Build-tools | 30.0.3, 33.0.1, 34.0.0, 35.0.0, 36.0.0 |
| ADB | 1.0.41 / 36.0.0 (SDK platform-tools) |
| Python | 3.14.6 (miniconda) |
| ripgrep | No standalone binary; only Claude Code's built-in `rg` shell function |
| unzip / jq | Info-ZIP 6.00 (system) / jq 1.7.1 (system) |
| System bash | 3.2.57 (`/bin/bash`) |

## Changes made

| Change | Command | Reason |
|---|---|---|
| Installed jadx 1.5.7 | `brew install jadx` | Required by the skill |
| Installed Apktool 3.0.3 | `brew install apktool` | Resource decoding (optional, approved) |
| Installed bash 5.3.20 | `brew install bash` | Skill scripts `fingerprint.sh` / `find-api-calls.sh` need bash ≥ 4 (confirmed failure on 3.2) |
| Pulled in openjdk 27.0.1.1 (keg-only) | jadx/apktool formula dependency | Approved by user; not linked, not on PATH |
| Upgraded shared libs | jadx dependency chain | cairo 1.18.6, fontconfig 2.18.4, glib 2.90.2, harfbuzz 15.2.0, libx11 1.8.14, libxrender 0.9.13, little-cms2 2.20, lz4 1.11.1, xorgproto 2026.1; new: ncurses 6.6 |
| Cloned skill repo | `git clone` to `~/tool-review/android-reverse-engineering-skill`, detached at reviewed commit | Review + local install source |
| Installed Claude plugin (project scope) | see `SKILL_INSTALLATION.md` | Requested |
| Created project `.claude/settings.json` | — | Security config (see `SECURITY_REVIEW.md`) |
| Created workspace dirs, `.gitignore`, `CLAUDE.md`, `.jadx/` | — | Step 7 |

Install flags used: `HOMEBREW_NO_INSTALLED_DEPENDENTS_CHECK=1` (prevents upgrading unrelated dependents).

**Not changed:** shell profiles (`~/.zshrc` etc.), global `JAVA_HOME`, jenv, Flutter config, Gradle config,
Android SDK, `~/.claude/settings.json`, login shell, `/bin/bash`.

## Java note
The Homebrew jadx/apktool launchers use `JAVA_HOME="${JAVA_HOME:-<brew openjdk 27>}"`. Because your
`JAVA_HOME` points at jenv's 17.0.15, **jadx and apktool run on your existing JDK 17**; openjdk 27 is only a fallback.

## Flutter compatibility (post-install evidence)
`flutter doctor -v` after install is identical to the baseline: Flutter ✓, Android toolchain uses the
Android Studio JBR 21.0.7, Xcode ✓, Chrome ✓. The only issue, "Some Android licenses not accepted",
**existed before this setup**. `java_home -V` lists the same two JVMs as before (openjdk 27 is keg-only and not registered).

## Workspace
`input/ analysis/ decompiled/ vendor-docs/ gateway-docs/ architecture/ android/ backend/ tests/ reports/ artifacts/ scripts/`
(+ `.gitkeep` files). No git repository was initialized; no remotes added.

Vendor APK already present at project root (left untouched):
`SmartVending_V1.03_2026.04.03.apk`: 11,093,222 bytes,
SHA-256 `c82a573186d73f6f9547e96cb1625fc4791e8628464ffa4454c5091bff70acd1`.

## Manual actions required
1. **Restart Claude Code** in `/Users/jo/Desktop/app` so the new skill, `/decompile` command, and project settings load into a fresh session.
2. Optionally move the APK into `input/` yourself (it is gitignored either way).
3. Optional: `flutter doctor --android-licenses` (pre-existing warning, unrelated to this setup).

## Rollback
```bash
# Plugin + marketplace (project scope)
cd /Users/jo/Desktop/app
claude plugin uninstall android-reverse-engineering@android-reverse-engineering-skill --scope project
claude plugin marketplace remove android-reverse-engineering-skill
rm -rf ~/tool-review/android-reverse-engineering-skill

# Tools (openjdk is removed automatically only if nothing else needs it)
brew uninstall jadx apktool bash
brew autoremove            # removes now-unneeded openjdk 27 / ncurses
# Shared-lib upgrades (cairo, glib, harfbuzz, …) are normal Homebrew upgrades; downgrading is not recommended.

# Project config
rm -rf .claude/ .jadx/ CLAUDE.md     # review first; .gitignore and folders can stay
```
