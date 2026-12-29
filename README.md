# Passport-M1 — Android 16 (unofficial, experimental)

[简体中文](README.zh-CN.md)

**Status: `r12-test-newm1`, first public test candidate — source + documentation release. No ROM images are distributed from this repository yet.**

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

## Known limitations / honest caveats

- SIM/voice/SMS/mobile-data full acceptance testing is in progress; until every advertised combination passes under default settings, this build is **not** claimed as "insert SIM and it works". No test SIM → no support claim.
- The Settings "About" page shows 内核版本 “无法获取”; the kernel is 4.19.321+ (check via ADB). Vendor security patch string shows the stock 2023-06 baseline.
- microG is not Google Play certification: no Pay/Integrity/DRM/banking/push guarantees.
- KernelSU root and first-boot ADB root are **enabled by default** (maintainer decision 2026-12-29; release reviewer recommended off — disagreement recorded). Treat always-on root as a deliberate security risk; prefer opt-in flags when building for others.

## Proprietary components

WeChat, the stock BlackBerry IME APK, MediaTek IMS, and the stock vendor/system images are **third-party copyrighted software and are not in this repository**. `prebuilt/FETCH.md` documents every fetchable component (URL, SHA-256, signer) and how to self-supply the rest; build switches default those integrations off when the files are absent, and the build fails loudly if a switch is on with files missing. A separate **private** mirror may exist for the maintainer's own devices — it is not a redistribution channel.

## Kernel source

The kernel (4.19.321+ “fb19”, GPL-2.0, KernelSU kernel side from rsuntk/KernelSU `078583be`) lives in the companion repository **[guyiicn/passport-m1-kernel](https://github.com/guyiicn/passport-m1-kernel)** — corresponding source for the kernel binary in `boot_a`.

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
