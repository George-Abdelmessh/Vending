# Skill Installation

_Date: 2026-12-05_

## Source
| Item | Value |
|---|---|
| Repository | https://github.com/SimoneAvogadro/android-reverse-engineering-skill |
| Reviewed commit | **`0c7cf89830993df7dfc178498f69952262808bea`** (2026-10-11, "docs: add third-party software notices") |
| Latest tag at review | v1.7.0 (manifests declare plugin version **1.5.0**) |
| Local clone | `/Users/jo/tool-review/android-reverse-engineering-skill` (detached HEAD at the commit above, 0 modified files) |
| License | Apache-2.0 |

## Install method (local reviewed clone, project scope)
I used the Claude Code CLI equivalents of the documented `/plugin` slash commands:
```bash
cd /Users/jo/Desktop/app
claude plugin validate /Users/jo/tool-review/android-reverse-engineering-skill          # ✔ passed
claude plugin marketplace add /Users/jo/tool-review/android-reverse-engineering-skill --scope project
claude plugin install android-reverse-engineering@android-reverse-engineering-skill --scope project
```
The interactive equivalents, if you ever need them, are:
```
/plugin marketplace add /Users/jo/tool-review/android-reverse-engineering-skill
/plugin install android-reverse-engineering@android-reverse-engineering-skill
```

## Where it is registered
- Project settings `/Users/jo/Desktop/app/.claude/settings.json`:
  `extraKnownMarketplaces.android-reverse-engineering-skill` (source `directory`, `autoUpdate: false`)
  and `enabledPlugins["android-reverse-engineering@android-reverse-engineering-skill"]: true`.
- `~/.claude/plugins/installed_plugins.json`: scope `project`, projectPath `/Users/jo/Desktop/app`,
  `gitCommitSha 0c7cf898…`, installPath `~/.claude/plugins/cache/android-reverse-engineering-skill/android-reverse-engineering/1.5.0`.
- `claude plugin list` reports **Read from:** the local clone `…/tool-review/…/plugins/android-reverse-engineering`.
  The clone is therefore the live plugin code. Edits to `~/tool-review` are denied in project permissions.
- The plugin is **only active in this project folder**. The global `~/.claude/settings.json` was not changed.

## Verification evidence
| Check | Result |
|---|---|
| `claude plugin list` | `android-reverse-engineering@android-reverse-engineering-skill`, Version 1.5.0, Scope: project, Status ✔ enabled |
| `claude plugin details` | Skills (2): `android-reverse-engineering`, `decompile` · Agents 0 · Hooks 0 · MCP servers 0 · LSP 0 · ~262 always-on tokens |
| `claude plugin validate` (plugin) | Provides skill `android-reverse-engineering:android-reverse-engineering` and command `android-reverse-engineering:decompile` · ✔ passed |
| Skill discoverable / `/decompile` registered | Registered per the above. It appears in the slash menu **after restarting Claude Code** in this folder (the current session was started before install). |
| `check-deps.sh` | exit 0, required deps OK (see `DEPENDENCY_INVENTORY.md`) |
| `decompile.sh` | Decompiled a self-built test JAR inside the sandbox: 1 Java file, correct source |
| `fingerprint.sh` | Works with bash 5 (tested on a dummy file); needs to run outside the sandbox (macOS `mktemp -t`) |
| `find-api-calls.sh` | Works with bash 5 inside the sandbox |

## Known script issues on macOS (functional, not security)
1. `fingerprint.sh` (`${var,,}`) and `find-api-calls.sh` (`declare -A`) need bash ≥ 4. Fixed by installing Homebrew bash 5.
2. `decompile.sh` `print_structure` uses GNU `find -printf`, which BSD find lacks. The package summary prints
   `(none)` plus a "find: -printf" error. Decompilation itself is unaffected.
3. `check-deps.sh` misreads Java as version 4 inside the Claude sandbox. Workaround: `env -u JAVA_TOOL_OPTIONS`.
4. `fingerprint.sh` uses `mktemp -t`, which on macOS always writes to `/var/folders/…/T`. The sandbox blocks this.

## Updating (only with approval)
Auto-update is off. To move to a newer upstream version: `git -C ~/tool-review/android-reverse-engineering-skill fetch`,
review the diff (`git diff 0c7cf898..<new>`), check out the new commit, then run
`claude plugin marketplace update android-reverse-engineering-skill` and `claude plugin update …`.
Both `update` commands are **denied** in project permissions. You must run them yourself or lift the rule.

## Removal
```bash
cd /Users/jo/Desktop/app
claude plugin uninstall android-reverse-engineering@android-reverse-engineering-skill --scope project
claude plugin marketplace remove android-reverse-engineering-skill
rm -rf ~/tool-review/android-reverse-engineering-skill
```
