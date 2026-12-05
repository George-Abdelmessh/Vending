# assets/

Decoded from the APK. Small items are copied here; the large packer blobs are **inventoried, not duplicated** (they live in
`../../decompiled/smartvending-apktool/assets/`).

| Asset | Size | Copied here? | What it is |
|---|---|---|---|
| `.jgapp` | 16 B | ✅ | 360 Jiagu marker file |
| `dexopt/baseline.prof` | ~1.6 KB | ✅ | ART baseline profile (format `pro\0` v010). Index-based; **no class names** recoverable |
| `dexopt/baseline.profm` | ~1.5 KB | ✅ | Baseline profile metadata |
| `libjiagu.so` | 857,828 B | ❌ inventoried | 360 Jiagu packer runtime (ARM32) |
| `libjiagu_a64.so` | 1,171,016 B | ❌ inventoried | 360 Jiagu packer runtime (ARM64) |
| `libjiagu_x64.so` | 911,592 B | ❌ inventoried | 360 Jiagu packer runtime (x86-64) |
| `libjiagu_x86.so` | 815,116 B | ❌ inventoried | 360 Jiagu packer runtime (x86) |

**No bundled web UI** (`assets/www`, HTML/JS) exists — consistent with the WebView loading remote content. No cleartext configuration,
catalog, or credentials are present in assets.
