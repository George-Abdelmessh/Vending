# 05 — Hardware Integration Assessment

_Date: 2026-12-05 · No hardware was contacted; no control commands were examined, reconstructed, or invoked._

## Evidence matrix

| Interface | Evidence in APK | Status | Confidence |
|---|---|---|---|
| **MDB** (cashless/coin/bill bus) | None (no strings, libs, or SDK visible) | UNKNOWN | — |
| **RS232 / UART** | No `libserial_port.so` or other serial JNI library; no `/dev/tty*` strings in visible artifacts | UNKNOWN; **no visible evidence** | Medium (absence) |
| **RS485** | None | UNKNOWN | — |
| **USB** (host / USB-serial) | No `android.hardware.usb.host` feature, no `USB_DEVICE_ATTACHED` filter, no USB-serial libs | No evidence | Medium (absence) |
| **Bluetooth** | `BLUETOOTH` (legacy) only; no `BLUETOOTH_ADMIN/CONNECT/SCAN` | Weak; probably unused on API 31+ | Low |
| **JNI** | Only ZBar (barcode) and libiconv; Jiagu runtime | CONFIRMED: **no hardware JNI** | High |
| **Manufacturer SDK** | None visible | UNKNOWN (payload) | — |
| **Android bound services** | No exported/bound services; no AIDL | CONFIRMED absent (manifest) | High |
| **Native hardware libraries** | None | CONFIRMED absent (in `lib/`) | High |
| **External payment terminal** | No terminal SDK, NFC, or intents | No evidence | Medium (absence) |
| **Separate controller board** | `SocketService` FGS type includes `connectedDevice`; no on-device I/O libs | INFERRED (indirect) | Low–Medium |
| **Camera** | ZBar scanner | CONFIRMED | High |

## Interpretation

Android vending apps that drive a controller over a serial port almost always ship a native serial library such as `libserial_port.so`.
**This APK ships none.** That leaves several possibilities, none of which can be confirmed statically:

1. **H1: Network-connected controller.** The controller board has its own connectivity (Ethernet/Wi-Fi/4G, or a LAN link to the Android board),
   and vend commands go via the cloud or a local socket (`SocketService`). INFERRED, most consistent with the evidence.
2. **H2: Pure-Java serial access.** The device is rooted or has `/dev/ttyS*` permissions preconfigured, and the app opens the device with plain
   file I/O. Possible on dedicated vending boards. UNKNOWN.
3. **H3: Companion system app.** A separate manufacturer system app or service on the board owns the hardware, and this app talks to it through
   non-exported mechanisms or sockets. UNKNOWN.
4. **H4: Hardware code is in a native library not in this APK** (e.g. preinstalled in `/system/lib`). UNKNOWN.

## Responsibilities (best current model)

```mermaid
flowchart LR
  subgraph Android["Android board (this APK)"]
    UI[WebView UI]
    Sock[SocketService]
    Cam[QR scanner]
  end
  subgraph Ctl["Machine controller (UNKNOWN link)"]
    Motors[Spiral/lift motors]
    Sensors[Drop sensors · temp · door]
    Cash[Coin/bill/MDB peripherals?]
  end
  Cloud[(Manufacturer cloud)]
  UI <--> Cloud
  Sock <--> Cloud
  Sock -. H1/H2/H3 .-> Ctl
  Cloud -. H1 direct? .-> Ctl
```

| Responsibility | Android app | Controller | Status |
|---|---|---|---|
| Customer UI, product display | ✔ | | CONFIRMED (WebView) |
| Payment UI (QR) | ✔ | | INFERRED |
| Payment authorisation | | | INFERRED **cloud** |
| Motor actuation, drop sensing, safety interlocks | | ✔ | INFERRED (industry norm; not in APK) |
| Cash peripherals (if any) | | ✔ | UNKNOWN |
| Telemetry / remote management | ✔ (socket) | ? | INFERRED |

## Publicly documented / manufacturer interfaces

**None identified in the APK.** No exported APIs, SDK documentation references, or open protocol markers. I made no web searches because
of the project's no-external-query rule for code-derived identifiers. You should request interface documentation from the manufacturer
directly (see `05-MANUFACTURER-DEPENDENCIES.md`).

## Recommended non-invasive physical check (for you, optional)

With the machine **powered off**, photograph the controller board and wiring. Look for an MDB connector (Molex-style 6-pin), RS232/DB9,
RS485 terminals, or a USB cable between the Android board and the controller, and note the board's model labels. That resolves H1–H4 without
software analysis. Do not power-cycle peripherals or operate doors and motors for this purpose.
