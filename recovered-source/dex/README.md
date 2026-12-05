# dex/

## `classes.dex` (4,545,224 bytes)
The real DEX container extracted from the APK. **Opening it in a DEX viewer shows only 4 class definitions — this is correct, not an error.**

- DEX header `class_defs_size = 4` → `com.stub.StubApp`, `com.tianyu.util.{a, Configuration, DtcLoader}`.
- The header's data section ends at byte **15,504**. The remaining **4,529,720 bytes (99.7%)** are an opaque blob appended after the DEX
  structure — the encrypted application, consumed by `libjiagu` at runtime.
- There is **no second DEX** in the APK and no cleartext secondary DEX in `assets/`.

To obtain readable DEX for the real classes you need the **runtime-decrypted** DEX (dumped from a running, authorized instance). That is not
present on disk and was not produced in this session (see `../documentation/CODE_RECOVERY_FEASIBILITY.md`).

This file is a byte-for-byte copy of the APK entry and is kept here only so a reviewer can inspect the stub with their own DEX tools. The
original APK itself is untouched.
