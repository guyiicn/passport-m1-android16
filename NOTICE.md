# NOTICE

[中文](NOTICE.zh-CN.md)

Passport-M1 Android 16 is an unofficial community project. It is not affiliated with or endorsed by
BlackBerry, Google, MediaTek, Tencent, crDroid, LineageOS, TrebleDroid, microG or any app author
listed below. Product names are used only to describe compatibility.

Full license texts are in [`LICENSES/`](LICENSES/).

## This project's own files

| Path | License |
|---|---|
| `device/passport/m1/` (except the folders listed below), `build/`, `scripts/`, `patches/passport/`, docs | Apache-2.0 ([`LICENSE`](LICENSE)) |
| `device/passport/m1/keyboard/` | GPL-3.0 — derived from [xwtk/bb_harpocrat_kbsync](https://github.com/xwtk/bb_harpocrat_kbsync) commit `d2b7abb329280135fa9e68291f96d92224d32eba`; see the folder's `LICENSE` and `PROVENANCE.json` |
| `device/passport/m1/microg/wallpaper/` and the copies in `wallpaper-overlay/` | adaptation, see "Wallpaper" below |

## Upstream source (not stored here, fetched by `repo` from `manifests/`)

| Component | Source | License |
|---|---|---|
| Android Open Source Project `android-16.0.0_r4` | https://android.googlesource.com | Apache-2.0 and the licenses of the individual projects |
| crDroid 16.0 | https://github.com/crdroidandroid | Apache-2.0 and per-project licenses |
| LineageOS components used by crDroid | https://github.com/LineageOS | Apache-2.0 and per-project licenses |
| TrebleDroid patch set (MisterZtr/LineageOS_gsi `7bf212f4`) and device/phh/treble (`ad694645`) | https://github.com/MisterZtr/LineageOS_gsi, https://github.com/TrebleDroid/device_phh_treble | per-project licenses (AOSP projects: Apache-2.0) |
| `patches/upstream/*` | backports from crDroid / TrebleDroid staging; three local fixes | the license of the project each patch applies to; original author headers kept |

## Apps fetched by `scripts/fetch-prebuilts.sh` (not stored here)

| App | Version | License | Source code |
|---|---|---|---|
| microG Services (GmsCore) | 0.3.19.252432 | Apache-2.0 | https://github.com/microg/GmsCore |
| microG Companion (FakeStore) | 0.3.19.52225 | Apache-2.0 | https://github.com/microg/FakeStore |
| Aurora Store | 4.8.6 | GPL-3.0-or-later | https://gitlab.com/AuroraOSS/AuroraStore |
| Droid-ify | 0.7.8 | GPL-3.0-or-later | https://github.com/Droid-ify/client |
| Obtainium | 1.7.4 | GPL-3.0-only | https://github.com/ImranR98/Obtainium |
| ntfy | 1.25.2 | Apache-2.0 | https://github.com/binwiederhier/ntfy-android |
| Fossify Messages | 1.10.3 | GPL-3.0 | https://github.com/FossifyOrg/Messages tag `1.10.3` (`60f3557b`) |
| DAVx⁵ | 4.5.24.1-ose | GPL-3.0 | https://github.com/bitfireAT/davx5-ose tag `v4.5.24.1-ose` (`db126a24`) |
| KernelSU manager (+ `ksud`, `libadbroot.so` extracted from it) | v3.3.1-64-g6e2a78db | GPL-3.0 | https://github.com/tiann/KernelSU commit `6e2a78db` |

The microG native libraries (`lib/arm64/*.so`) are extracted unchanged from GmsCore.apk and carry the
licenses of their upstream projects (Conscrypt, Cronet, LLVM libc++, Mapbox GL Native, OpenCV, AndroidX
camera image processing). They have not been checked one by one.

microG is not Google Play Services and has no Google certification. No guarantee is made for Google
Pay, Play Integrity, DRM, banking apps or Google push delivery.

## Kernel

The `boot_a` image of the test build contains the Passport-M1 4.19.321 kernel. Its source is in the
**passport-m1-kernel** repository (GPL-2.0), including KernelSU kernel support from
[rsuntk/KernelSU](https://github.com/rsuntk/KernelSU) commit `078583bef7ff723796f81fa46b073b5f33322fa4`.

## Wallpaper "Passport Noir 03"

- Handset photo: *BlackBerry Passport (15358073442)*, Maurizio Pesce, via Wikimedia Commons,
  [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/) —
  https://commons.wikimedia.org/wiki/File:BlackBerry_Passport_(15358073442).jpg
  Changes: equal-proportion scaling and rotation, crop/mask, on-screen UI removed, window reflections
  added inside the display, compositing and color grading.
- Wood texture: *Wood051* by ambientCG, [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) —
  https://ambientcg.com/view?id=Wood051
- Unofficial design. No endorsement by the photographer, ambientCG or BlackBerry.

## Not distributed

Components the build can use but that this project does not distribute:
- third-party copyrighted files this project has no right to redistribute: MediaTek IMS, the stock
  BlackBerry keyboard, WeChat, the stock vendor/system/boot-ramdisk images of the device;
- `wxpad` (WeChat tablet-mode module): license unknown;
- NeoZygisk and Vector: open-source code-injection frameworks, kept out of this repository by project
  decision.

See [`prebuilt/FETCH.md`](device/passport/m1/prebuilt/FETCH.md).

## Signing

Test builds are signed with the public AOSP **test keys**, although the build tag reads
`release-keys`. `vbmeta_system` is signed with a private project key that is not published.
