# native/

Static ELF analysis (read-only, via a Python `.dynsym` parser) of the libraries shipped in the APK. **None of these contain the
application's business logic** — that is DEX, not native. Included for completeness and to characterize the packer.

| Library | Location in APK | ABIs | Identity | Business logic? |
|---|---|---|---|---|
| `libzbarjni.so` | `lib/<abi>/` | all 5 | Open-source **ZBar** barcode/QR JNI bindings (`net.sourceforge.zbar`). 47 JNI exports. | No (3rd-party scanner) |
| `libiconv.so` | `lib/<abi>/` | all 5 | Open-source **GNU libiconv** (charset conversion); ZBar dependency. | No |
| `libjiagu.so`, `libjiagu_a64.so`, `libjiagu_x64.so`, `libjiagu_x86.so` | `assets/` | 4 variants | **Qihoo 360 Jiagu** packer runtime. Fully stripped: **0 exported dynamic symbols** (uses `JNI_OnLoad` dynamic registration). | No (protector) |
| `libjgdtc.so` | referenced by `DtcLoader`, **not present** | — | Optional Jiagu module | — |

## Files here
- `libzbarjni.symbols.txt` — full JNI export list per ABI.
- `libiconv.symbols.txt` — identity note + key exports.

## Why the packer lib was not analyzed further
`libjiagu*.so` is the commercial protection runtime. Reverse-engineering it to understand or reproduce the decryption would be
**circumventing the protection** — out of scope and not authorized here. Its presence is documented; its internals are not examined.
The binaries themselves remain in `../../decompiled/smartvending-apktool/assets/` and are **not duplicated** into this tree.
