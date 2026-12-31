# Passport-M1 — Android 16 (unofficial, experimental)

[简体中文](README.zh-CN.md)

**Status: `r12-test-newm1`, first public test candidate.** Source, docs and (attached to the release) the test ROM images; the `super.img` embeds third-party components by maintainer decision — see the release notes declaration.

An Android 16 (crDroid 16, microG — no Google apps) build for the **new M1 hardware variant**. Verified Boot stays enabled; there are no integrity-warning workarounds here.

## Build your own images (agent guide)

This repository does not ship images; an agent (or you) builds them from source. On a 64-bit Linux host with ~500 GB free:

1. **Sync the Android source tree** exactly as pinned: `repo init` + `repo sync` using [`manifests/passport-m1.xml`](manifests/passport-m1.xml) (crDroid 16.0 manifest `7aeb04f9`, AOSP `android-16.0.0_r4`, 1194 projects, TrebleDroid inputs pinned in [`manifests/upstream-lock.json`](manifests/upstream-lock.json)). No git submodules.
2. **Fetch the FOSS prebuilt APKs**: `PASSPORT_RELEASE_BASE=https://github.com/guyiicn/passport-m1-android16/releases/download/v0.1.0-test scripts/fetch-prebuilts.sh` — verifies file SHA-256, then the APK signing certificate, for every microG/FOSS APK, the microG native libs, and the KernelSU manager (`ksud`/`libadbroot.so` are extracted from it). Place them in `device/passport/m1/prebuilt/`.
3. **Self-supply the third-party files** (WeChat, BlackBerry IME APK, MediaTek IMS, wxpad, NeoZygisk/Vector — see [`prebuilt/FETCH.md`](prebuilt/FETCH.md)); `--verify-self-supplied` checks them against the hashes the project tested. **Honest limitation:** the build switches are not implemented yet — today only IMS is silently skipped when missing, and the tree does not build without the self-supplied files.
4. **Apply the patches**: `build/apply-device-patches.py` (0001–0021), then check the product with `build/verify-product-variables.py`.
5. **Build and package**: lunch `lineage_passport_m1_microg-m1-userdebug`, run `m`, then package the five images with `build/package-newm1.sh` (`boot_a`, `vbmeta_a`, `vbmeta_system_a`, `vbmeta_vendor_a`, `super`). AVB is signed with test keys; reproducibility from a fresh checkout is **not verified** yet.

Then read the flashing section below — and never skip the full-readback verification.


## What this is

- Device tree, patches, and build scripts for `lineage_passport_m1_microg`.
- A flashing guide for terminal agents and careful humans ([docs/flash-agent](docs/flash-agent/en.md), [中文](docs/flash-agent/zh-CN.md)), with an incident catalog.
- Release notes and verification checklists bound to exact image hashes.

## What this is not (yet)

- **Not a signed, redistributable binary release.** The build embeds stock vendor components and vendor IMS; redistribution permission is not resolved, and the displayed `release-keys` label does not reflect production signing. Obtain your own legally acquired copies of those components to build.

## Hardware warning

The old and new M1 units share marketing names but have **different DTBO/vendor baselines**. Images built here target the new M1 (`vbmeta_a` carries the new-unit dtbo digest). Never flash by marketing name or USB ID alone.

## Flashing summary

Only **Download Only** with the original SP Flash Tool + download agent, writing exactly five A-slot partitions: `boot_a`, `vbmeta_a`, `vbmeta_system_a`, `vbmeta_vendor_a`, `super`. `super` is shared across slots and replacing it can change the logical B-slot layout. Full byte-compared readback of all five partitions plus PGPT is required before calling a flash successful. Never Format All / Firmware Upgrade; never write `preloader`, LK, `misc`, `seccfg`, calibration/identity partitions, or `userdata` as part of a routine flash. A factory reset is a separate, explicitly authorized step.

See [docs/flash-agent/en.md](docs/flash-agent/en.md) for the full procedure, progress-window requirements, and stop conditions.

## r12-test highlights

- crDroid 16 (Android 16), kernel 4.19.321+ (fb19), microG services + companion.
- **Fossify Messages** 1.10.3 as the clean-first-boot default SMS app (GPL-3.0); AOSP Messaging kept as fallback.
- **DAVx⁵** 4.5.24.1-ose bundled as an optional CardDAV/CalDAV sync tool (GPL-3.0); nothing preconfigured.
- Default wallpaper "Passport Noir 03" (device photo © Maurizio Pesce, CC BY 2.0, modified; wood texture ambientCG Wood051, CC0 — unofficial design, no BlackBerry endorsement).
- China Unicom (carrier ID 1436) is **LTE-only** on this candidate by an approved carrier-config policy; other carriers are untouched.
- KernelSU (kernel side: rsuntk/KernelSU `078583be`; manager: a tiann/KernelSU CI build installed at first boot into `/data/app`) — root and first-boot ADB root are **on by default** (maintainer decision; see Known limitations).
- Legacy incompatible SMS databases (vendor `user_version=670020`) are preserved fail-closed into `mmssms.db.legacy-<ver>/` with SHA-256 manifests; old messages are **not** auto-imported.

## Added apps (vs the stock system)

| App | Package | Version | Role |
|---|---|---|---|
| microG Services | com.google.android.gms | 0.3.19.252432 | open-source Play-services replacement (Apache-2.0) |
| microG Companion | com.android.vending | 0.3.19.52225 | open-source Play Store front-end (Apache-2.0) |
| Aurora Store | com.aurora.store | 4.8.6 | store client (GPL-3.0+) |
| Droid-ify | com.looker.droidify | 0.7.8 | F-Droid client (GPL-3.0+) |
| Obtainium | dev.imranr.obtainium.fdroid | 1.7.4 | build-channel installer (GPL-3.0) |
| ntfy | io.heckel.ntfy | 1.25.2 | push/notification client (Apache-2.0) |
| Fossify Messages | org.fossify.messages | 1.10.3 | **default SMS app** on clean boot, via product overlay (GPL-3.0) |
| DAVx⁵ | at.bitfire.davdroid | 4.5.24.1-ose | optional CardDAV/CalDAV sync; nothing preconfigured (GPL-3.0) |
| KernelSU manager | me.weishu.kernelsu | v3.3.1-64-g6e2a78db | installed at first boot into `/data/app` (GPL-3.0) |

Retained from the stock/AOSP side: AOSP Messaging (SMS fallback), the stock-derived **BlackBerry IME** (re-signed; provides the Passport one-row bar), and Etar/Contacts. Private-test additions (self-supplied, not in this repository): WeChat 8.0.80 with its tablet-mode automation (wxpad, NeoZygisk, Vector). Sources, hashes and signatures: [`NOTICE.md`](NOTICE.md) and `device/passport/m1/prebuilt/*/SOURCES.md`.

## Hardware support status

Honest status on the reference new-M1 handset; "verified" means observed on this exact build or recorded during the r11→r12 runs. Everything unlisted is untested.

| Function | Status | Basis |
|---|---|---|
| Display / touch | ✅ verified | normal operation and screenshots across r11/r12 |
| Physical keyboard, v530 one-row bar | ✅ verified | runtime audit + user reports |
| Wi-Fi | ✅ verified | r11 runtime audit |
| USB charging (one scenario) | ✅ single snapshot | icon/state only — **no fast-charge claim** |
| Camera, Bluetooth, sensors, GPS, audio | ✅ user-verified on this build (2026-12-29 day test) | working per owner's report |
| **NFC** | ❌ **no NFC hardware in this handset** | no NFC controller present — do not expect NFC features |
| Face unlock | ✅ working after re-enrollment | user-verified; biometrics must be re-enrolled after a clean boot |
| Keyboard text sliding (“fly-typing”) | ❌ not implemented | the fly-typing / key-glide input feature is not in this build |
| Mobile data / VoLTE / calls / dual SIM (China Mobile ×2) | ✅ user-verified on this build (2026-12-29 day test) | dual China Mobile SIMs tested: calls, SMS and data working |
| China Unicom | ✅ works in **LTE-only** mode | policy limits Unicom (carrier ID 1436) to LTE; no Unicom 5G |
| China Telecom | ❓ not tested | no test SIM — no support claim |
| SMS receive | ✅ on r11 (user + radio logs); 🔄 re-testing on r12 | day-test in progress |
| Google Pay / DRM-L1 / banking / SafetyNet-style checks | ❌ not supported claims | microG is not Google certification |
| OTA updates | ❌ none | images are flashed manually |

## Known limitations / honest caveats

- SIM status is per-carrier: China Mobile dual-SIM (calls/SMS/data) and China Unicom LTE-only (calls/SMS/data per owner's 2026-12-29 day test) are owner-verified; China Telecom untested. Re-test after OTA-like changes before claiming support.
- The Settings "About" page shows 内核版本 “无法获取”; the kernel is 4.19.321+ (check via ADB). Vendor security patch string shows the stock 2023-06 baseline.
- microG is not Google Play certification: no Pay/Integrity/DRM/banking/push guarantees.
- KernelSU root and first-boot ADB root are **enabled by default** (maintainer decision 2026-12-29; release reviewer recommended off — disagreement recorded). Treat always-on root as a deliberate security risk; prefer opt-in flags when building for others.

## Proprietary components

WeChat, the stock BlackBerry IME APK, MediaTek IMS, and the stock vendor/system images are **third-party copyrighted software and are not in this repository**. `prebuilt/FETCH.md` documents every fetchable component (URL, SHA-256, signer) and how to self-supply the rest; build switches default those integrations off when the files are absent, and the build fails loudly if a switch is on with files missing. A separate **private** mirror may exist for the maintainer's own devices — it is not a redistribution channel.

## Kernel source

The kernel (4.19.321+ “fb19”, GPL-2.0, KernelSU kernel side from rsuntk/KernelSU `078583be`) lives in the companion repository **[guyiicn/passport-m1-kernel](https://github.com/guyiicn/passport-m1-kernel)** — corresponding source for the kernel binary in `boot_a`.

**Kernel upgrade vs stock:** the handset shipped with Linux **4.14.186**; this ROM runs **4.19.321+ (“fb19”)** — the Xiaomi mt6877 `lineage-21` 4.19.321 base (`e01b96d7…`) plus local changes (Truly ILI9881P panel, Synaptics DSX touch, sensors, charger, panic/probe pstore hooks, watchdog compat, KernelSU UAPI-6 support). The manager/manager-kernel pairing and the rebuild status are documented in the kernel repository; reproducibility from a fresh checkout is **not verified** yet.

## Screenshots

| | |
|---|---|
| ![Home screen](docs/images/passport-m1-desktop-20261229-123852.png) | ![About device](docs/images/passport-m1-r12test-version-20261229-132616.png) |
| ![Android version](docs/images/passport-m1-r12test-version-detail-20261229-132740.png) | ![Build info](docs/images/passport-m1-r12test-kernel-build-20261229-132752.png) |

Full-resolution originals and the stock-recovery capture are in [docs/images/](docs/images/SCREENSHOTS.md).

## Verification

Every release binds `SHA256SUMS`, an AVB chain verification log, and a full-readback transcript to its tag. See [RELEASE_NOTES/](RELEASE_NOTES/) for the current candidate.

## License

Device-tree/build code: Apache-2.0 (see [LICENSE](LICENSE)). Bundled GPL apps keep their own licenses — full texts ship in [NOTICE.md](NOTICE.md). Wallpaper/photo credits in [device/passport/m1/microg/wallpaper/](device/passport/m1/microg/wallpaper/).
