#!/usr/bin/env python3
"""inspect_dex.py — offline DEX validator/inspector for the SmartVending recovery pipeline.

Pure standard-library. Reads one or more .dex files and emits a JSON report:
  sha256, size, structural validation (magic/version/endian/header, adler32, sha1),
  defined class count, defined class descriptors, package list, and a
  manufacturer / protection-stub / third-party classification.

No network. No writes. Input is treated as untrusted data (run with `python3 -I`).
"""
import sys, json, hashlib, zlib, struct

MANUFACTURER_PREFIXES = ("Lcom/mdl668/", "Lcom/chinavem/")
PROTECTION_PREFIXES   = ("Lcom/stub/", "Lcom/tianyu/", "Lcom/qihoo/", "Lcom/secshell/", "Lcom/nagain/")

def uleb128(buf, off):
    result = 0; shift = 0
    while True:
        b = buf[off]; off += 1
        result |= (b & 0x7f) << shift
        if not (b & 0x80):
            break
        shift += 7
    return result, off

def read_mutf8(buf, off):
    # skip the uleb128 utf16 length, then read bytes to NUL
    _, p = uleb128(buf, off)
    end = buf.find(b"\x00", p)
    return buf[p:end].decode("utf-8", "replace")

def classify(desc):
    if desc.startswith(MANUFACTURER_PREFIXES): return "manufacturer"
    if desc.startswith(PROTECTION_PREFIXES):   return "protection"
    return "third_party"

def inspect(path):
    out = {"file": path}
    try:
        d = open(path, "rb").read()
    except Exception as e:
        return {"file": path, "error": f"read failed: {e}"}
    out["size_bytes"] = len(d)
    out["sha256"] = hashlib.sha256(d).hexdigest()
    errors = []

    if len(d) < 0x70:
        return {**out, "valid": False, "errors": ["too small to be a DEX"]}

    magic = d[:8]
    out["magic"] = magic.decode("latin1").replace("\n", "\\n").rstrip("\x00")
    if magic[:4] != b"dex\n":
        return {**out, "valid": False, "errors": ["bad magic (not a DEX)"]}
    ver = d[4:7].decode("latin1")
    out["dex_version"] = ver
    if ver not in ("035", "036", "037", "038", "039"):
        errors.append(f"unusual dex version {ver!r}")

    checksum = struct.unpack_from("<I", d, 8)[0]
    signature = d[12:32]
    file_size   = struct.unpack_from("<I", d, 0x20)[0]
    header_size = struct.unpack_from("<I", d, 0x24)[0]
    endian_tag  = struct.unpack_from("<I", d, 0x28)[0]
    out["declared_file_size"] = file_size
    out["header_size"] = header_size
    out["endian_tag"] = hex(endian_tag)
    if header_size != 0x70:
        errors.append(f"header_size {header_size} != 0x70")
    if endian_tag != 0x12345678:
        errors.append(f"endian_tag {hex(endian_tag)} != 0x12345678")
    if file_size > len(d):
        errors.append(f"declared file_size {file_size} > actual {len(d)}")
    out["trailing_bytes"] = max(0, len(d) - file_size) if file_size <= len(d) else 0

    # bound for integrity math
    span = file_size if (0x70 <= file_size <= len(d)) else len(d)
    out["adler32_ok"] = (zlib.adler32(d[12:span]) & 0xffffffff) == checksum
    out["sha1_ok"] = hashlib.sha1(d[32:span]).digest() == signature
    if not out["adler32_ok"]: errors.append("adler32 checksum mismatch")
    if not out["sha1_ok"]:    errors.append("sha1 signature mismatch")

    # class_defs → defined classes
    string_ids_off = struct.unpack_from("<I", d, 0x3C)[0]
    type_ids_off   = struct.unpack_from("<I", d, 0x44)[0]
    class_defs_size = struct.unpack_from("<I", d, 0x60)[0]
    class_defs_off  = struct.unpack_from("<I", d, 0x64)[0]
    out["class_defs_size"] = class_defs_size

    descriptors = []
    try:
        for i in range(class_defs_size):
            class_idx = struct.unpack_from("<I", d, class_defs_off + i * 32)[0]
            desc_str_idx = struct.unpack_from("<I", d, type_ids_off + class_idx * 4)[0]
            sdata_off = struct.unpack_from("<I", d, string_ids_off + desc_str_idx * 4)[0]
            descriptors.append(read_mutf8(d, sdata_off))
    except Exception as e:
        errors.append(f"class parse error after {len(descriptors)}: {e}")

    buckets = {"manufacturer": [], "protection": [], "third_party": []}
    packages = {}
    for desc in descriptors:
        buckets[classify(desc)].append(desc)
        if desc.startswith("L") and desc.endswith(";") and "/" in desc:
            pkg = desc[1:desc.rfind("/")].replace("/", ".")
            packages[pkg] = packages.get(pkg, 0) + 1
    out["defined_classes"] = len(descriptors)
    out["counts"] = {k: len(v) for k, v in buckets.items()}
    out["manufacturer_classes"] = sorted(c[1:-1].replace("/", ".") for c in buckets["manufacturer"])
    out["packages"] = dict(sorted(packages.items()))
    out["valid"] = not any(e for e in errors if "mismatch" not in e)  # mismatches are warnings for carved dex
    out["errors"] = errors
    return out

def main():
    if len(sys.argv) < 2:
        print(json.dumps({"error": "usage: inspect_dex.py <file.dex> [...]"})); return 2
    reports = [inspect(p) for p in sys.argv[1:]]
    # duplicate detection by sha256
    seen = {}
    for r in reports:
        h = r.get("sha256")
        if h:
            r["duplicate_of"] = seen.get(h)
            if h not in seen:
                seen[h] = r["file"]
    print(json.dumps({"dex_count": len(reports), "unique": len(seen), "reports": reports}, indent=2))
    return 0

if __name__ == "__main__":
    sys.exit(main())
