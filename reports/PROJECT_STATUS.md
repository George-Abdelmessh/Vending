# Project Status

_Last updated: 2026-12-05 · Session: read-only discovery (Phases 0–10)_

## Phase tracker

| Phase | Status | Deliverables | Notes |
|---|---|---|---|
| 0 Preflight | ✅ Done (PASS, 2 notes) | `analysis/00-PREFLIGHT.md` | Hash OK; plugin @ `0c7cf898` clean; sandbox active; **auto mode was active, not default** |
| 1 Fingerprint | ✅ Done | `analysis/01-APK-FINGERPRINT.md`, `.json` | **360 Jiagu packer detected**; used `scripts/fingerprint-local.sh` |
| 2 Decompilation | ✅ Tools completed · ⛔ code recovery BLOCKED | `analysis/02-DECOMPILATION-REPORT.md`, `decompiled/smartvending/`, `decompiled/smartvending-apktool/` | 6 Java files (stub only); hash re-verified |
| 3 Architecture | ✅ Done (limited evidence) | `analysis/03-*.md` (3 files) | WebView shell; no IPC surface |
| 4 Business workflow | ✅ Done (mostly INFERRED/UNKNOWN) | `analysis/04-*.md` (3 files) | |
| 5 Hardware | ✅ Done (mostly UNKNOWN) | `analysis/05-*.md` (2 files) | No hardware libs in APK |
| 6 Payment architecture | ✅ Done | `analysis/06-*.md` (3 files) | Payment INFERRED cloud-side |
| 7 Security assessment | ✅ Done | `reports/STATIC_SECURITY_ASSESSMENT.md` | 15 findings + not-assessable list |
| 8 Feasibility | ✅ Done | `architecture/INTEGRATION_FEASIBILITY_MATRIX.md`, `RECOMMENDED_INTEGRATION_APPROACH.md`, `INTEGRATION_BLOCKERS.md` | |
| 9 Middleware proposal | ✅ Done (gateway-agnostic) | `architecture/PROPOSED_PAYMENT_MIDDLEWARE.md`, `PROPOSED_TRUST_MODEL.md` | |
| 10 Final report | ✅ Done | `reports/APK_DISCOVERY_REPORT.md` | |
| 11 Vendor & gateway discovery | ⏸ Awaiting owner | — | Needs manufacturer + gateway docs |

## Integrity log

| When | SHA-256 of `input/SmartVending_V1.03_2026.04.03.apk` | Result |
|---|---|---|
| Phase 0 | `c82a573186d73f6f9547e96cb1625fc4791e8628464ffa4454c5091bff70acd1` | ✅ match |
| After Phase 2 | same | ✅ match |
| End of session | same (11,093,222 bytes, mtime unchanged 2026-12-05 22:03:44) | ✅ match |

Pinned skill repo at end: HEAD `0c7cf89830993df7dfc178498f69952262808bea`, 0 modified files.

## Workspace changes this session

| Path | Change |
|---|---|
| `scripts/fingerprint-local.sh` | **New.** Copy of skill `fingerprint.sh`; only change: `mktemp -d "${TMPDIR:-/tmp}/apkfp.XXXXXX"`. Header documents provenance |
| `decompiled/smartvending/` | jadx output (gitignored) |
| `decompiled/smartvending-apktool/` | apktool decode output (gitignored) |
| `.jadx/apktool-framework/` | apktool framework dir (gitignored) |
| `analysis/tmp/` | jadx/apktool run logs (gitignored) |
| `analysis/*.md`, `architecture/*.md`, `reports/{STATIC_SECURITY_ASSESSMENT,APK_DISCOVERY_REPORT,PROJECT_STATUS}.md` | New reports |

## Not done (by design)

Unpacking or decrypting the packed code; running, installing, modifying, rebuilding, or signing the APK; device/ADB interaction; network requests; manufacturer or
gateway contact; web searches; `find-api-calls.sh` (pointless on stub-only output, and it prints secrets); Vineflower/dex2jar (not installed, and irrelevant).

## Open decisions for the owner

1. Send the manufacturer questionnaire (`APK_DISCOVERY_REPORT.md` §11).
2. Name the payment gateway and supply its documentation.
3. Decide whether to authorise a **test-machine, destination-only** network observation in a future session.
4. Switch Claude Code to default permission mode for future sessions if required.
5. Keep written confirmation that vendor-code processing through Claude is permitted (SECURITY_REVIEW #13).
