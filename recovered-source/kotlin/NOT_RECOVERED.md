# Kotlin — NOT RECOVERED

No Kotlin **source** was recovered.

- The app is built with Kotlin (coroutines 1.6.1, `DebugProbesKt`, `kotlin_builtins` metadata), but every Kotlin class is inside the
  encrypted 360 Jiagu payload.
- The only Kotlin artifact outside the payload is the runtime's **`*.kotlin_builtins`** metadata
  (`decompiled/smartvending/resources/kotlin/…`). These are binary descriptors of the Kotlin standard library's built-in types — **not**
  application source, and of no value for reading business logic. They are left in the original decompile output rather than copied here.
- Note: `.kotlin_module` files (which would help recover Kotlin package/class names) are **absent** from this APK — stripped. So even after a
  future runtime unpack, Kotlin metadata-based name recovery (the skill's Phase 3.5) may yield less than usual.

Decompiled Java that happens to represent Kotlin-origin library glue is in `../java/kotlin/` (just `DebugProbesKt`).
