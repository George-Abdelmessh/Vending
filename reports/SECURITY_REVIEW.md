# Security Review: android-reverse-engineering-skill

_Reviewed commit `0c7cf89830993df7dfc178498f69952262808bea` · 2026-12-05_

## Verdict
**Approved for local use.** No telemetry, data collection, uploads, credential access, hooks, MCP servers,
or hidden content were found. The only network activity is in `install-dep.sh`, and it was **not executed**:
dependencies were installed via Homebrew instead.

## Scope reviewed (every tracked file)
`.claude-plugin/marketplace.json`, `plugins/…/.claude-plugin/plugin.json`, `commands/decompile.md`, `SKILL.md`,
all 6 reference docs + `third_party_hosts.txt`, `README.md`, `PRIVACY.md`, `THIRD_PARTY_NOTICES.md`, `LICENSE`,
`.gitattributes`, `icon.png` (verified as a plain 1024×1024 PNG), and all bash scripts (`check-deps`, `install-dep`,
`decompile`, `fingerprint`, `find-api-calls`, `recover-kotlin-names`, `lookup-name`). The `.ps1` scripts are
Windows-only, are never invoked on macOS, and were checked only for network patterns.

## Findings

| # | Area | Finding | Severity | Disposition |
|---|---|---|---|---|
| 1 | Plugin surface | Only 1 skill + 1 command. **No hooks, no MCP servers, no agents, no LSP.** Nothing runs automatically. | Info | OK |
| 2 | `/decompile` frontmatter | `allowed-tools` pre-approves only `check-deps.sh`, `decompile.sh *`, Read, Glob, Grep. The `install-dep.sh` call it suggests is **not** pre-approved, so it would still prompt. | Low | OK |
| 3 | `install-dep.sh` | Downloads "latest" GitHub releases (jadx/vineflower/dex2jar) **without checksum or signature verification** when Homebrew isn't used. | Medium | **Not executed.** Homebrew (bottle checksums) used instead. |
| 4 | `install-dep.sh` | `add_to_profile` **appends to `~/.zshrc`** (PATH, `FERNFLOWER_JAR_PATH`) on non-brew paths. Writes to `/tmp` with `mktemp`; `rm -rf ~/.local/share/<tool>` before reinstall. | Medium | **Not executed.** Shell profile edits are denied in project permissions. |
| 5 | `install-dep.sh` | Invokes `sudo` for apt/dnf/pacman (Linux only). Not reachable on macOS with brew present. | Low | N/A |
| 6 | `decompile.sh` | `rm -rf` only on its own `mktemp -d` XAPK extraction dir. Writes output to `<name>-decompiled` in the CWD by default. | Low | Always pass `-o decompiled/<name>` |
| 7 | `fingerprint.sh` | `rm -rf` only on its own `mktemp` dir (trap). Reads the APK with `unzip`/`strings`. | Info | OK |
| 8 | `find-api-calls.sh` | Greps decompiled sources for URLs and secrets and **prints** them. No network calls. | Info | Output can contain vendor secrets. Keep it local and out of git. |
| 9 | `recover-kotlin-names.sh` / `lookup-name.sh` | Inline Python: regex over `.java` files, writes mapping JSON/TSV, runs `grep` via subprocess with list args (no shell injection). | Info | OK |
| 10 | Network / exfiltration | No `curl`/`wget`/`nc`/upload/telemetry in any script except `install-dep.sh`/`.ps1` downloads. All URLs are GitHub, apktool.org, or developer.android.com. | Info | OK |
| 11 | Credentials | No script reads env secrets, `~/.ssh`, keychains, or tokens. The "auth" search only scans the given source directory. | Info | OK |
| 12 | Hidden content | No control characters or zero-width characters found in md/sh/json/txt files. No prompt-injection instructions in SKILL.md or the reference docs. | Info | OK |
| 13 | Data to Anthropic | Per PRIVACY.md and by design, decompiled code that Claude reads is sent to Anthropic as model context. | **Note** | Accept consciously. Confirm this is allowed by your vendor agreement / NDA. |
| 14 | Supply chain | Plugin is read directly from the local clone, pinned to the reviewed commit; marketplace `autoUpdate: false`. | Info | Plugin/marketplace `update` denied in project permissions |

## Claude Code security configuration applied
File: `/Users/jo/Desktop/app/.claude/settings.json` (**project scope only**; `~/.claude/settings.json` untouched).

- **Sandbox enabled** (`sandbox.enabled: true`), `autoAllowBashIfSandboxed: false`, so normal permission prompts still apply.
- **Bypass-permissions mode disabled** (`permissions.disableBypassPermissionsMode: "disable"`).
- **Read denied** (tools and sandbox): `~/.ssh`, `~/.gnupg`, `~/.aws`, `~/.azure`, `~/.config/gcloud`, `~/.kube`,
  `~/.docker/config.json`, `~/.netrc`, `~/.npmrc`, `~/.pypirc`, `~/.git-credentials`, `~/.config/gh`,
  `~/Library/Keychains`, `~/.android/*.keystore`, `~/.android/adbkey`, and anywhere: `*.jks *.keystore *.p12 *.pfx *.pem *.key`,
  `key.properties`, `keystore.properties`, `.env`, `.env.*`.
- **Edit denied:** shell profiles, `~/.ssh`, `~/.gradle`, `~/.jenv`, Flutter SDK, Android SDK, the reviewed clone (`~/tool-review`),
  global Claude settings.
- **Always ask:** `curl wget scp sftp ssh rsync nc ncat ftp gh`, `git push/remote`, `adb install/push/shell/uninstall`,
  `apksigner jarsigner zipalign`, `apktool b/build`, `brew pip npm`, `claude plugin *`, WebFetch, WebSearch.
- **Denied network destinations (sandbox):** paste/upload/tunnel/scanner services (pastebin, transfer.sh, file.io, 0x0.st,
  paste.ee, hastebin, ngrok, webhook.site, requestbin, gist raw, VirusTotal). No domains are pre-allowed, so any other
  network access prompts.
- **env:** `JADX_CONFIG_DIR`, `JADX_CACHE_DIR`, `JADX_OPTS=-Djava.io.tmpdir=…` point jadx at the project-local `.jadx/`
  so it runs inside the sandbox without write access to `~/Library`.
- `.gitignore` blocks APK/XAPK/AAB/DEX/JAR, `input/ decompiled/ artifacts/` contents, env files, keys/keystores/certs,
  payment/merchant credential patterns, logs/pcap/HAR, temp files, `.jadx/`, `.claude/settings.local.json`.

## Residual risks and limits
1. **Deny lists are not a full allowlist.** "Unrelated projects" are protected by Claude Code's default behaviour
   (reads/writes outside the working directory need approval) plus the denies above, not by a hard block.
   A stricter option is `permissions.blockReadsOutsideWorkingDirectories: true`. It would also block Claude from reading
   the plugin's own reference docs in `~/tool-review`, so I did not enable it. Tell me if you want it.
2. **`fingerprint.sh` cannot run inside the sandbox** (macOS `mktemp -t` → `/var/folders/…/T`). Options:
   (a) approve a one-off unsandboxed run each time (current default), or
   (b) add `sandbox.filesystem.allowWrite: ["/var/folders/46/bkfc700n1sb__g1ymsprfp5m0000gp/T"]` (your per-user temp dir).
   This would loosen the sandbox slightly, so it was **not applied without approval**.
3. **Auto mode is on in your user settings.** In auto mode, a classifier rather than you approves many actions. The `ask` rules
   above still force prompts for the listed commands. For maximum control during vendor analysis, consider switching
   to default mode (`/config` → permission mode) for this project.
4. Homebrew dependency upgrades (cairo, glib, harfbuzz, etc.) are routine but did change shared libraries outside this project.
5. The plugin decompiles code that Claude then reads; see finding 13.
