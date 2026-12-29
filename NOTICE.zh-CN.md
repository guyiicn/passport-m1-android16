# 第三方声明（NOTICE）

[English](NOTICE.md)

Passport-M1 Android 16 是非官方社区项目，跟黑莓、Google、联发科、腾讯、crDroid、LineageOS、TrebleDroid、
microG 以及下文列出的任何应用作者都没有关联，也没有得到他们的认可。文中出现的产品名只用来说明兼容对象。

许可证全文在 [`LICENSES/`](LICENSES/)。

## 本项目自己的文件

| 路径 | 许可 |
|---|---|
| `device/passport/m1/`（下面两项除外）、`build/`、`scripts/`、`patches/passport/`、文档 | Apache-2.0（见 [`LICENSE`](LICENSE)） |
| `device/passport/m1/keyboard/` | GPL-3.0：派生自 [xwtk/bb_harpocrat_kbsync](https://github.com/xwtk/bb_harpocrat_kbsync) commit `d2b7abb3`，见该目录的 `LICENSE` 和 `PROVENANCE.json` |
| `device/passport/m1/microg/wallpaper/` 及 `wallpaper-overlay/` 里的副本 | 改编作品，见下文“壁纸” |

## 上游源码（不存放在本仓库，由 `repo` 按 `manifests/` 拉取）

| 组件 | 来源 | 许可 |
|---|---|---|
| AOSP `android-16.0.0_r4` | https://android.googlesource.com | Apache-2.0，以及各项目自己的许可 |
| crDroid 16.0 | https://github.com/crdroidandroid | Apache-2.0，以及各项目自己的许可 |
| crDroid 使用的 LineageOS 组件 | https://github.com/LineageOS | Apache-2.0，以及各项目自己的许可 |
| TrebleDroid 补丁集（MisterZtr/LineageOS_gsi `7bf212f4`）和 device/phh/treble（`ad694645`） | 见英文版链接 | 各项目自己的许可（AOSP 项目为 Apache-2.0） |
| `patches/upstream/*` | crDroid / TrebleDroid staging 的回移补丁，另有三个本地修复 | 跟随补丁所作用项目的许可，保留原作者信息 |

## 由 `scripts/fetch-prebuilts.sh` 下载的应用（不存放在本仓库）

| 应用 | 版本 | 许可 | 源码 |
|---|---|---|---|
| microG Services（GmsCore） | 0.3.19.252432 | Apache-2.0 | https://github.com/microg/GmsCore |
| microG Companion（FakeStore） | 0.3.19.52225 | Apache-2.0 | https://github.com/microg/FakeStore |
| Aurora Store | 4.8.6 | GPL-3.0-or-later | https://gitlab.com/AuroraOSS/AuroraStore |
| Droid-ify | 0.7.8 | GPL-3.0-or-later | https://github.com/Droid-ify/client |
| Obtainium | 1.7.4 | GPL-3.0-only | https://github.com/ImranR98/Obtainium |
| ntfy | 1.25.2 | Apache-2.0 | https://github.com/binwiederhier/ntfy-android |
| Fossify Messages | 1.10.3 | GPL-3.0 | https://github.com/FossifyOrg/Messages tag `1.10.3`（`60f3557b`） |
| DAVx⁵ | 4.5.24.1-ose | GPL-3.0 | https://github.com/bitfireAT/davx5-ose tag `v4.5.24.1-ose`（`db126a24`） |
| KernelSU manager（以及从中提取的 `ksud`、`libadbroot.so`） | v3.3.1-64-g6e2a78db | GPL-3.0 | https://github.com/tiann/KernelSU commit `6e2a78db` |

microG 的原生库（`lib/arm64/*.so`）是从 GmsCore.apk 原样提取的，许可跟随各自的上游项目（Conscrypt、Cronet、
LLVM libc++、Mapbox GL Native、OpenCV、AndroidX 相机图像处理），没有逐个核对。

microG 不是 Google Play 服务，没有 Google 认证。不保证 Google Pay、Play Integrity、DRM、银行类应用和 Google
推送能用。

## 内核

测试版的 `boot_a` 里是 Passport-M1 4.19.321 内核。它的源码在 **passport-m1-kernel** 仓库（GPL-2.0），其中的
KernelSU 内核支持来自 [rsuntk/KernelSU](https://github.com/rsuntk/KernelSU) commit `078583be`。

## 壁纸“Passport Noir 03”

- 手机照片：*BlackBerry Passport (15358073442)*，作者 Maurizio Pesce，来自 Wikimedia Commons，
  [CC BY 2.0](https://creativecommons.org/licenses/by/2.0/)。
  改动：等比缩放和旋转、裁切/遮罩、去掉屏幕上的界面、在屏幕内加窗户反光、合成和调色。
- 木纹：ambientCG 的 *Wood051*，[CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)。
- 非官方设计，摄影师、ambientCG 和黑莓都没有为它背书。

## 不分发的组件

构建可以用到、但本项目不分发的组件：
- 本项目无权再分发的第三方版权文件：MTK IMS、原厂黑莓键盘、微信，以及这台设备原厂的 vendor/system/boot
  ramdisk 镜像；
- `wxpad`（微信平板模式模块）：许可不明；
- NeoZygisk 和 Vector：开源的代码注入框架，按项目决定不放进本仓库。

见 [`prebuilt/FETCH.md`](device/passport/m1/prebuilt/FETCH.md)。

## 签名

测试版用公开的 AOSP **测试密钥**签名，但构建标签显示的是 `release-keys`。`vbmeta_system` 用项目私钥签名，
私钥不公开。
