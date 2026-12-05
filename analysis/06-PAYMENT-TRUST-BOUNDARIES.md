# 06 — Payment Trust Boundaries

```mermaid
flowchart LR
  subgraph TB1["TB-1 Customer device (untrusted)"]
    Phone[Customer wallet app]
  end
  subgraph TB2["TB-2 Kiosk Android board (semi-trusted; physically exposed)"]
    Web[WebView UI<br/>remote content]
    Shell[Native shell<br/>packed]
    WXE[WXPayEntryActivity<br/>exported]
  end
  subgraph TB3["TB-3 Manufacturer cloud (trusted by vendor design; opaque to us)"]
    Orders[Orders / payment state]
    Mgmt[Remote mgmt / OTA]
  end
  subgraph TB4["TB-4 Payment provider (authoritative for money)"]
    PSP[Gateway]
  end
  subgraph TB5["TB-5 Machine controller (authoritative for dispensing)"]
    Ctl[Controller + sensors]
  end
  Phone -- pays --> PSP
  PSP -- signed notification --> Orders
  Web <-- "HTTP(S)? cleartext allowed" --> Orders
  Shell <-- socket --> Orders
  Mgmt -- APK updates --> Shell
  Shell -. unknown link .-> Ctl
  WXE -. client-side result .-> Shell
```

| Boundary | Crossing | Trust question | Status | Risk if wrong |
|---|---|---|---|---|
| TB-1 → TB-4 | Customer pays | Provider authenticates the customer | Provider's responsibility | — |
| TB-4 → TB-3 | Payment notification | Does the cloud verify notification signatures **and** query status? | UNKNOWN | Forged "paid" |
| TB-3 ↔ TB-2 (web) | UI content, order/QR display | Is the transport TLS-only? Cleartext is **permitted** by config (CONFIRMED) | UNKNOWN usage | MITM alters QR/price, injects JS into the WebView |
| TB-3 ↔ TB-2 (socket) | Vend instructions, status | Is the channel authenticated and encrypted? Are vend commands bound to a paid order? | UNKNOWN | Unauthorised vend |
| TB-2 internal | `WXPayEntryActivity` result | Does the app treat the client-side SDK result as proof of payment? | UNKNOWN | Spoofed success by a local app |
| TB-3 → TB-2 | OTA APK | Signature continuity is enforced by Android for in-place updates (CONFIRMED platform behaviour); transport security UNKNOWN | Partly mitigated | Malicious update only if the key is compromised, or on a first install over a different package |
| TB-2 ↔ TB-5 | Dispense command / result | Does the controller require any authorisation, or does it obey any command from the board? | UNKNOWN | Physical-access abuse |

### Principles for the future integration (normative)

1. **Money truth** lives only at TB-4 and is imported to our backend via authenticated evidence (signed webhook + server-side status query).
2. **Vend authorisation** is issued only by a server that has verified money truth, and is bound to one order ID.
3. The kiosk (TB-2) is treated as **untrusted for payment state**. It can display, but it cannot assert.
4. No design may weaken TB-5 safety interlocks or bypass the manufacturer's vend authorisation.
