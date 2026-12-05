# 03 — Application Dependency Inventory

_Source: `META-INF/*.version` (45 files), `META-INF/services/*`, `META-INF/DEPENDENCIES`, `org/apache/http/version.properties`, resource markers,
native lib inventory. Library **code** is inside the encrypted payload; only metadata is visible. The payload may contain further dependencies._

## Confirmed by version metadata

| Group | Artifact | Version |
|---|---|---|
| androidx.activity | activity | 1.6.0 |
| androidx.annotation | annotation-experimental | 1.3.0 |
| androidx.appcompat | appcompat / appcompat-resources | 1.6.1 |
| androidx.arch.core | core-runtime | 2.1.0 |
| androidx.core | core / core-ktx | 1.9.0 |
| androidx.databinding | viewbinding | 7.3.0-rc01 |
| androidx.emoji2 | emoji2 / emoji2-views-helper | 1.2.0 |
| androidx.fragment | fragment | 1.3.6 |
| androidx.lifecycle | runtime / viewmodel / viewmodel-savedstate / livedata-core | 2.5.1 |
| androidx.lifecycle | livedata 2.0.0 · process 2.4.1 | — |
| androidx.startup | startup-runtime | 1.1.1 |
| androidx.savedstate | savedstate | 1.2.0 |
| androidx (misc.) | asynclayoutinflater, cardview, coordinatorlayout, cursoradapter, customview, documentfile, drawerlayout, interpolator, legacy-support-core-ui/utils, loader, localbroadcastmanager, print, recyclerview, slidingpanelayout, swiperefreshlayout, viewpager | 1.0.0 |
| androidx (misc.) | tracing 1.0.0, transition 1.0.0, vectordrawable 1.1.0, vectordrawable-animated 1.1.0, versionedparcelable 1.1.1 | — |
| com.google.android.material | material | **1.0.0-rc01** (2018 pre-release) |
| android.support.design | material | 1.0.0-beta01 |
| org.jetbrains.kotlinx | kotlinx-coroutines-core / -android | 1.6.1 |
| org.apache.httpcomponents | httpcore | **4.4.4** (2015) |
| Build | Android Gradle Plugin | 7.3.0-rc01 |

## Confirmed present, version unknown

| Library | Evidence | Concern |
|---|---|---|
| Alibaba **fastjson** (1.x line implied by `com.alibaba.fastjson.support.jaxrs` package) | `META-INF/services/javax.ws.rs.ext.{MessageBodyReader,MessageBodyWriter,Providers}` | Versions < 1.2.83 have critical autoType deserialization flaws (e.g. CVE-2022-25845). **Version cannot be verified.** See SEC-08 |
| OkHttp | `okhttp3/internal/publicsuffix/publicsuffixes.gz` | Version unknown (3.x or 4.x) |
| Kotlin stdlib | `kotlin/*.kotlin_builtins`, `DebugProbesKt.bin` | — |
| BGAQRCode-Android (zbar module) | `cn.bingoogolapple.qrcode.zbar.ZBarView` in layout | — |
| ZBar (native) + libiconv | `lib/*/libzbarjni.so`, `libiconv.so` | LGPL components. **Licence compliance is a consideration for any redistribution** |
| EasyPermissions | `pub.devrel.easypermissions.*` activity | — |
| Qihoo 360 Jiagu runtime | `assets/libjiagu*.so`, `com.stub`, `com.tianyu.util` | Closed-source protector with native code; `ENABLE_CRASH_REPORT=true` |

## Inferred

| Library | Evidence | Confidence |
|---|---|---|
| Tencent WeChat OpenSDK | `wxapi.WXPayEntryActivity` naming convention | Medium |

## Not observed (cannot rule out inside payload)

Retrofit, Gson, Moshi, Room, Firebase, Play Services, Alipay SDK, UnionPay SDK, serial-port libraries (`android-serialport-api`, `libserial_port.so`),
USB-serial libraries, MDB libraries. Note that serial/USB libraries normally need a **native** `.so`, and none is shipped. See 05.
