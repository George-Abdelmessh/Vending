#!/usr/bin/env bash
# process-dex.sh — turn legitimately obtained, runtime-decrypted DEX files into
# readable source, organized by real package names, for manual inspection.
#
# It NEVER unpacks, decrypts, runs, or installs anything. It only processes DEX
# files that are ALREADY present (placed there by an authorized runtime dump).
# No network. All output stays under the project.
#
# Usage:
#   scripts/process-dex/process-dex.sh [INPUT_DIR] [OUT_ROOT]
#     INPUT_DIR default: recovered-source/dex/runtime
#     OUT_ROOT  default: recovered-source
#
# Steps: discover → sha256 → validate → dedupe → packages → class count →
#        JADX decompile → smali (if baksmali present) → preserve originals →
#        split manufacturer/third-party/protection → record errors → update index.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJ="$(cd "$HERE/../.." && pwd)"
INPUT="${1:-$PROJ/recovered-source/dex/runtime}"
OUT_ROOT="${2:-$PROJ/recovered-source}"

JADX="$(command -v jadx || true)"
BAKSMALI="$(command -v baksmali || true)"
INSPECT="$HERE/inspect_dex.py"

PRESERVED="$INPUT/_preserved"
REPORTS="$INPUT/_reports"
OUT_JAVA="$OUT_ROOT/app-src/java"
OUT_SMALI="$OUT_ROOT/app-src/smali"
OUT_TP="$OUT_ROOT/dependencies/third-party-src"
OUT_PROT="$OUT_ROOT/dependencies/protection-stub-src"
IDX="$OUT_ROOT/app-src/SOURCE_INDEX_GENERATED.md"

bucket_for() { # $1 = source-relative path like com/mdl668/shop/X.java
  case "$1" in
    com/mdl668/*|com/chinavem/*) echo "$OUT_JAVA" ;;
    com/stub/*|com/tianyu/*|com/qihoo/*|com/secshell/*|com/nagain/*) echo "$OUT_PROT" ;;
    *) echo "$OUT_TP" ;;
  esac
}

echo "== SmartVending DEX processing =="
echo "input:  $INPUT"
echo "out:    $OUT_ROOT"
[ -z "$JADX" ] && { echo "ERROR: jadx not found on PATH"; exit 1; }
mkdir -p "$INPUT"

# ---- Step 1: discover ----
shopt -s nullglob
DEX=( "$INPUT"/*.dex )
shopt -u nullglob
if [ ${#DEX[@]} -eq 0 ]; then
  cat <<EOF

No .dex files in $INPUT yet — nothing to process.
Pipeline is READY. When you have an authorized runtime dump, copy the .dex files
into that folder and re-run this script. See scripts/unpack/README.md for how to
capture them. Current blocker: the real DEX only exists in a running instance
(com.mdl668.shop is encrypted on disk by 360 Jiagu).
EOF
  exit 0
fi
echo "discovered ${#DEX[@]} dex file(s)"

mkdir -p "$PRESERVED" "$REPORTS" "$OUT_JAVA" "$OUT_SMALI" "$OUT_TP" "$OUT_PROT"

# ---- Steps 2-6: hash / validate / dedupe / packages / class count ----
echo "-> inspecting (sha256, structure, packages, class counts)"
python3 -I "$INSPECT" "${DEX[@]}" > "$REPORTS/MANIFEST.json"
python3 -I - "$REPORTS/MANIFEST.json" <<'PY'
import json,sys
m=json.load(open(sys.argv[1]))
print(f"   dex: {m['dex_count']}  unique: {m['unique']}")
for r in m["reports"]:
    dup = f"  DUPLICATE of {r['duplicate_of']}" if r.get("duplicate_of") else ""
    c=r.get("counts",{})
    print(f"   - {r['file'].split('/')[-1]}: valid={r.get('valid')} classes={r.get('defined_classes')} "
          f"[mfr={c.get('manufacturer',0)} tp={c.get('third_party',0)} prot={c.get('protection',0)}] "
          f"adler32_ok={r.get('adler32_ok')} sha1_ok={r.get('sha1_ok')}{dup}")
    for e in r.get("errors",[]): print(f"       ! {e}")
PY

# ---- Step 9: preserve originals (immutable copy + sidecar hash) ----
echo "-> preserving originals under _preserved/"
for f in "${DEX[@]}"; do
  base="$(basename "$f")"
  [ -f "$PRESERVED/$base" ] || cp "$f" "$PRESERVED/$base"
  shasum -a 256 "$f" | awk '{print $1}' > "$PRESERVED/$base.sha256"
done

# ---- Steps 7,8,10,11: decompile unique dex, split by owner, record errors ----
ERRLOG="$REPORTS/decompile-errors.log"; : > "$ERRLOG"
declare -A HASH_DONE=()
copied_j=0; copied_s=0
i=0
for f in "${DEX[@]}"; do
  base="$(basename "$f")"
  h="$(shasum -a 256 "$f" | awk '{print $1}')"
  if [ -n "${HASH_DONE[$h]:-}" ]; then echo "   skip duplicate $base"; continue; fi
  HASH_DONE[$h]=1
  i=$((i+1))
  stage="$REPORTS/stage_$i"; rm -rf "$stage"; mkdir -p "$stage"

  echo "-> jadx: $base"
  if ! jadx --no-res -d "$stage/jadx" "$f" > "$stage/jadx.log" 2>&1; then
    echo "[jadx non-zero exit] $base (partial output kept)" | tee -a "$ERRLOG"
  fi
  grep -cE 'JADX (WARN|ERROR)' "$stage/jadx.log" 2>/dev/null \
    | awk -v b="$base" '{print b": "$1" JADX WARN/ERROR lines"}' >> "$ERRLOG" || true

  # split decompiled java by owning package
  if [ -d "$stage/jadx/sources" ]; then
    ( cd "$stage/jadx/sources" && find . -name '*.java' -print0 ) | while IFS= read -r -d '' rel; do
      rel="${rel#./}"
      dst="$(bucket_for "$rel")"
      mkdir -p "$dst/$(dirname "$rel")"
      cp "$stage/jadx/sources/$rel" "$dst/$rel"
    done
    copied_j=$((copied_j + $(find "$stage/jadx/sources" -name '*.java' | wc -l | tr -d ' ')))
  fi

  # Step 8: smali (best-effort)
  if [ -n "$BAKSMALI" ]; then
    echo "-> baksmali: $base"
    if baksmali d "$f" -o "$stage/smali" >> "$stage/jadx.log" 2>&1; then
      ( cd "$stage/smali" && find . -name '*.smali' -print0 ) | while IFS= read -r -d '' rel; do
        rel="${rel#./}"
        case "$rel" in com/mdl668/*|com/chinavem/*) dst="$OUT_SMALI";; *) dst="$OUT_SMALI/_other";; esac
        mkdir -p "$dst/$(dirname "$rel")"; cp "$stage/smali/$rel" "$dst/$rel"
      done
      copied_s=$((copied_s + $(find "$stage/smali" -name '*.smali' | wc -l | tr -d ' ')))
    else
      echo "[baksmali failed] $base" | tee -a "$ERRLOG"
    fi
  fi
done
[ -z "$BAKSMALI" ] && echo "(smali skipped: no baksmali on PATH. Enable: install a baksmali CLI, then re-run.)" | tee -a "$ERRLOG"

# ---- Step 12: update generated index ----
echo "-> writing $IDX"
{
  echo "# Generated Source Index (runtime-recovered DEX)"
  echo
  echo "_Generated by scripts/process-dex/process-dex.sh on $(date '+%Y-%m-%d %H:%M')._"
  echo "_Primary navigation = manufacturer classes only. Third-party library source is under \`dependencies/third-party-src/\` and excluded here._"
  echo
  echo "## Inputs"
  echo '```'
  python3 -I - "$REPORTS/MANIFEST.json" <<'PY'
import json,sys
m=json.load(open(sys.argv[1]))
for r in m["reports"]:
    print(f"{r['file'].split('/')[-1]}  sha256={r.get('sha256','?')[:16]}…  classes={r.get('defined_classes')}  valid={r.get('valid')}")
PY
  echo '```'
  echo
  echo "## Manufacturer classes recovered (com.mdl668.* / com.chinavem.*)"
  echo
  if find "$OUT_JAVA" -name '*.java' | grep -q .; then
    ( cd "$OUT_JAVA" && find . -name '*.java' | sed 's|^\./||' | sort ) | while read -r rel; do
      cls="$(echo "$rel" | sed 's|/|.|g; s|\.java$||')"
      echo "- \`$cls\` — [app-src/java/$rel](java/$rel)"
    done
  else
    echo "_None yet._"
  fi
  echo
  echo "## Counts"
  echo "- manufacturer java files: $(find "$OUT_JAVA" -name '*.java' | wc -l | tr -d ' ')"
  echo "- third-party java files:  $(find "$OUT_TP" -name '*.java' | wc -l | tr -d ' ')"
  echo "- protection-stub java files: $(find "$OUT_PROT" -name '*.java' | wc -l | tr -d ' ')"
  echo "- manufacturer smali files: $(find "$OUT_SMALI" -name '*.smali' 2>/dev/null | wc -l | tr -d ' ')"
  echo
  echo "## Decompilation notes"
  echo '```'
  cat "$ERRLOG" 2>/dev/null || echo "(none)"
  echo '```'
} > "$IDX"

echo
echo "== done =="
echo "java copied: $copied_j   smali copied: $copied_s"
echo "manifest:    $REPORTS/MANIFEST.json"
echo "index:       $IDX"
echo "errors:      $ERRLOG"
