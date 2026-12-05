/*
 * dexdump.js — in-memory DEX dumper for an AUTHORIZED, owner-driven unpack of
 * SmartVending 1.03 (com.chinavem.zfcloud), which is packed with 360 Jiagu.
 *
 * Context: the app decrypts its real classes.dex into memory at startup. This
 * script captures those already-decrypted DEX images from the app's OWN memory.
 * It does NOT break, reverse, or defeat the packer's cryptography, and it does
 * not disable any security control. Run ONLY on an isolated test emulator you
 * control, against an APK you are authorized to analyze. Keep output local.
 *
 * Primary tool recommendation: `frida-dexdump` (maintained) usually works out of
 * the box — try it first. This script is a transparent, readable fallback.
 *
 * Usage (on YOUR machine, outside the Claude Code sandbox):
 *   frida -U -f com.chinavem.zfcloud -l dexdump.js --no-pause
 * Wait ~15–30s after boot for the dump pass, then: adb pull /sdcard/dexdump ./
 *
 * Caveat: 360 Jiagu is known to detect Frida/root/emulator and may crash or
 * refuse to run. If so, a rooted physical test device or a maintained unpacker
 * is the robust route. This script intentionally contains no anti-detection
 * evasion — that is out of scope.
 */
'use strict';

var OUT = '/sdcard/dexdump';
var DEX_MAGIC = [0x64, 0x65, 0x78, 0x0a]; // "dex\n"
var seen = {};

function ensureDir() {
  try {
    var F = Java.use('java.io.File');
    var d = F.$new(OUT);
    if (!d.exists()) d.mkdirs();
  } catch (e) { console.log('[!] mkdir: ' + e); }
}

function writeDex(base, size, tag) {
  try {
    var bytes = Memory.readByteArray(base, size);
    var fname = OUT + '/' + tag + '_' + base.toString(16) + '_' + size + '.dex';
    var fos = Java.use('java.io.FileOutputStream').$new(fname);
    fos.write(bytes);
    fos.close();
    console.log('[+] dumped ' + fname + ' (' + size + ' bytes)');
  } catch (e) { console.log('[!] write ' + base + ': ' + e); }
}

// Carve DEX images out of readable memory (frida-dexdump style).
// Note: Frida's protection filter is a MINIMUM mask, so 'r--' already includes
// rw- and r-x ranges — i.e. all readable memory, where decrypted DEX lives.
function scanMemory() {
  var ranges = Process.enumerateRanges({ protection: 'r--', coalesce: true });
  console.log('[*] scanning ' + ranges.length + ' readable ranges for DEX magic');
  ranges.forEach(function (r) {
    try {
      Memory.scanSync(r.base, r.size, '64 65 78 0a').forEach(function (m) {
        var b = m.address;
        // sanity: version "035/037/038/039" then valid file_size <= range tail
        var ver = Memory.readUtf8String(b.add(4), 3);
        if (['035', '036', '037', '038', '039'].indexOf(ver) < 0) return;
        var size = Memory.readU32(b.add(32)); // file_size @ 0x20
        if (size < 0x70 || size > 64 * 1024 * 1024) return;
        if (b.add(size) > r.base.add(r.size)) return;
        var key = b.toString();
        if (seen[key]) return; seen[key] = true;
        writeDex(b, size, 'scan');
      });
    } catch (e) { /* range vanished; ignore */ }
  });
  console.log('[*] scan pass complete; total dumped: ' + Object.keys(seen).length);
}

// Also catch in-memory class loaders explicitly (API 26+ InMemoryDexClassLoader).
function hookLoaders() {
  try {
    var IM = Java.use('dalvik.system.InMemoryDexClassLoader');
    IM.$init.overload('[Ljava.nio.ByteBuffer;', 'java.lang.ClassLoader').implementation = function (bufs, parent) {
      console.log('[*] InMemoryDexClassLoader with ' + bufs.length + ' buffer(s)');
      return this.$init(bufs, parent);
    };
  } catch (e) { /* not present on this API level */ }
}

Java.perform(function () {
  ensureDir();
  hookLoaders();
  // Jiagu decrypts during Application init; give it time, then scan twice.
  setTimeout(scanMemory, 8000);
  setTimeout(scanMemory, 20000);
  console.log('[*] dexdump armed; scans at 8s and 20s. Pull ' + OUT + ' afterwards.');
});
