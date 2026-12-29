# Prebuilt files

[中文](#中文)

This repository contains **no binary files**. `scripts/fetch-prebuilts.sh` downloads the open-source
APKs from their official sources and checks each one before placing it in `device/passport/m1/prebuilt/`:
first the file's SHA-256, then the APK signing certificate (SHA-256). A mismatch stops the script.

```sh
APKSIGNER=/path/to/apksigner scripts/fetch-prebuilts.sh                  # foss + microg + kernelsu
scripts/fetch-prebuilts.sh --only foss                                   # one group
PASSPORT_RELEASE_BASE=https://github.com/<owner>/passport-m1-android16/releases/download/<tag> \
  scripts/fetch-prebuilts.sh --only kernelsu
scripts/fetch-prebuilts.sh --verify-self-supplied                        # also check self-supplied files
```

## Fetched automatically

| File | Package / version | Source | License |
|---|---|---|---|
| `foss-apps/AuroraStore.apk` | com.aurora.store 4.8.6 (78) | F-Droid | GPL-3.0-or-later |
| `foss-apps/Droidify.apk` | com.looker.droidify 0.7.8 (780) | F-Droid | GPL-3.0-or-later |
| `foss-apps/Obtainium.apk` | dev.imranr.obtainium.fdroid 1.7.4 (23623) | F-Droid | GPL-3.0-only |
| `foss-apps/Ntfy.apk` | io.heckel.ntfy 1.25.2 (63) | F-Droid | Apache-2.0 |
| `foss-apps/FossifyMessages.apk` | org.fossify.messages 1.10.3 (27) | F-Droid (byte-identical to the GitHub release) | GPL-3.0 |
| `foss-apps/DAVx5.apk` | at.bitfire.davdroid 4.5.24.1-ose (405240100) | F-Droid | GPL-3.0 |
| `microg/GmsCore.apk` | com.google.android.gms 0.3.19.252432 (252432038) | microg.org F-Droid repo | Apache-2.0 |
| `microg/MicrogCompanion.apk` | com.android.vending 0.3.19.52225 (85222538) | microg.org F-Droid repo | Apache-2.0 |
| `microg/lib/arm64/*.so` (6) | extracted unchanged from GmsCore.apk | — | per upstream |
| `KernelSU_v3.3.1-64-g6e2a78db_32744-release.apk` | me.weishu.kernelsu v3.3.1-64-g6e2a78db (32744) | this project's GitHub release (unchanged copy) | GPL-3.0 |
| `ksu/ksud`, `ksu/libadbroot.so` | extracted unchanged from the KernelSU manager APK | — | GPL-3.0 |

Hashes and signer fingerprints are in the script and in `device/passport/m1/prebuilt/*/SOURCES.md`.

F-Droid builds are used, not GitHub builds, because Droid-ify updates these apps from F-Droid and an
update only installs over an APK with the same signer. F-Droid moves old versions to `/archive`;
the script tries both.

**KernelSU manager.** Built by the official tiann/KernelSU CI from commit `6e2a78db`
(GitHub Actions run 46333504883), signed with the official KernelSU key
`c371061b19d8c7d7d6133c6a9bafe198fa944e50c1b31c9d8daa8d7f1fc2d2d6`, file SHA-256
`2ec0974e678e9175603cb30d889873867d9d92b3ccbbdc579ec0a2f67ef8e683`. Actions artifacts need a
GitHub login and expire (90 days by default), so this project attaches the same file, unchanged, to
its own release; the run number is kept only as provenance. The kernel side is a different project
(rsuntk/KernelSU `078583be`, UAPI 6) — see the kernel repository README. The manager is installed into
`/data/app` at first boot, not placed in a system partition.

## Self-supplied (not distributed by this project)

MediaTek IMS, the BlackBerry keyboard and WeChat are third-party copyrighted files this project has no
right to redistribute; wxpad's license is unknown; NeoZygisk and Vector are open source but kept out of
this repository by project decision.
Put your own lawfully obtained copy at the path below; `--verify-self-supplied` checks it against
the hash of the copy this project tested. If a file is absent, its build switch stays off.

| Path | What | Effect when absent |
|---|---|---|
| `prebuilt/ims/ImsService.apk` | MediaTek IMS (`com.mediatek.ims`), re-signed | **No VoLTE calls and no SMS over IMS** on mainland China carriers |
| `prebuilt/HarpocratLatinIME.apk` | BlackBerry keyboard from the stock system, modified by `build/ime/` scripts and re-signed | No Passport one-row keyboard bar; AOSP keyboard is used |
| `prebuilt/wechat-tablet/wechat.apk` | WeChat 8.0.80 | WeChat tablet login automation is off |
| `prebuilt/wechat-tablet/wxpad.apk` | WeChat tablet-mode module | same |
| `prebuilt/wechat-tablet/NeoZygisk-*.zip`, `Vector-*.zip` | Zygisk / Xposed framework modules | same |

The project owner keeps these in a separate private repository for restoring their own device.
That repository is not public and its files may not be redistributed.

---

## 中文

本仓库**不含任何二进制文件**。`scripts/fetch-prebuilts.sh` 从官方来源下载这些开源 APK，逐个校验后才放进
`device/passport/m1/prebuilt/`：先核文件的 SHA-256，再核 APK 签名证书（SHA-256），任何一项不符就停止。
用法见上方英文部分。

**自动下载的文件**见上表：Aurora、Droid-ify、Obtainium、ntfy、Fossify Messages、DAVx⁵（都来自 F-Droid），
microG 两个 APK（microg.org 仓库），microG 的 6 个原生库（从 GmsCore.apk 原样提取），以及 KernelSU manager
（本项目 release 原样转载）和从它原样提取的 `ksud`、`libadbroot.so`。

用 F-Droid 构建而不用 GitHub 构建，是因为 Droid-ify 从 F-Droid 更新这些应用，只有签名相同才能覆盖安装。
F-Droid 会把旧版本移到 `/archive`，脚本两处都会尝试。

**KernelSU manager**：由官方 tiann/KernelSU 的 CI 从 commit `6e2a78db` 构建（GitHub Actions run
46333504883），用官方 KernelSU 密钥签名（证书 `c371061b…d2d6`），文件 SHA-256 `2ec0974e…e8683`。
Actions 的构建文件要登录 GitHub 才能下载，而且默认 90 天后过期，所以本项目把同一个文件原样附在自己的
release 上，run 号只作出处记录。内核侧是另一个项目（rsuntk/KernelSU `078583be`，UAPI 6），见内核仓库
README。manager 在首启时安装到 `/data/app`，不放进系统分区。

**需要自备的文件（本项目不分发）**：MTK IMS、黑莓键盘、微信是第三方版权文件，本项目无权再分发；wxpad 的许可
不明；NeoZygisk 和 Vector 是开源的，但按项目决定不放进本仓库。请把你自己合法取得的副本放到上表的路径，`--verify-self-supplied` 会跟本项目测试过的
副本哈希比对。文件不在，对应的构建开关就保持关闭：
- 缺 MTK IMS：国内运营商的 **VoLTE 通话和 IMS 短信都用不了**；
- 缺黑莓键盘：没有 Passport 一行栏，改用 AOSP 键盘；
- 缺微信相关文件：微信平板登录自动化关闭。

项目所有者把这些文件放在另一个私有仓库里，仅用于恢复自己的设备。那个仓库不公开，里面的文件不得再分发。
