# Passport-M1 — Android 16（非官方，实验性）

[English](README.md)

**状态：`r12-test-newm1`，首个公开测试候选。** 仓库提供源码与文档；[v0.1.0-test release](../../releases/tag/v0.1.0-test) 另外附带测试镜像（xz + `SHA256SUMS.images`）。

面向**新 M1 硬件变体**的 Android 16（crDroid 16，microG，无 Google 应用）构建。**保持 Verified Boot 开启**，不含任何绕过完整性告警的手段。

## Agent 指南 1 —— 刷写镜像（无需构建）

本仓库的 v0.1.0-test release 附带确切的测试镜像（xz 压缩）和 `SHA256SUMS.images`：

1. 下载五个 `*.img.xz` 和 `SHA256SUMS.images`；`xz -d` 解压；`sha256sum -c SHA256SUMS.images` —— 每一行都必须 OK。
2. 用原厂 SP Flash Tool（v5.2152）+ 原厂 DA，**Download Only**，只写五个 A 槽分区：`boot_a`、`vbmeta_a`、`vbmeta_system_a`、`vbmeta_vendor_a`、`super`。`super` 双槽共用，替换它可能改变逻辑 B 槽布局。
3. 信任前必须验证：五个分区全量回读逐字节 `cmp` + SHA-256，PGPT 与同机基线比对；然后开机核验（指纹、槽位、Verified Boot green、dm-verity enforcing、`sys.boot_completed=1`）。
4. 严禁 Format All / Firmware Upgrade；刷写时绝不写 `preloader`、LK、`misc`、`seccfg`、校准/身份分区或 `userdata`。恢复出厂是单独授权的步骤（只走受支持的 Recovery 界面）。

完整流程、进度窗要求和停机条件：[docs/flash-agent/zh-CN.md](docs/flash-agent/zh-CN.md)（English: [en.md](docs/flash-agent/en.md)）。

## Agent 指南 2 —— 从源码构建全部内容

**Android 源码树（五个镜像）：**

1. `repo init` + `repo sync`，使用 [`manifests/passport-m1.xml`](manifests/passport-m1.xml)（crDroid 16.0 `7aeb04f9`、AOSP `android-16.0.0_r4`、1194 个项目；TrebleDroid pin 见 [`manifests/upstream-lock.json`](manifests/upstream-lock.json)）。
2. 获取 FOSS 预编译：`PASSPORT_RELEASE_BASE=https://github.com/guyiicn/passport-m1-android16/releases/download/v0.1.0-test scripts/fetch-prebuilts.sh`；第三方文件按 [`prebuilt/FETCH.md`](prebuilt/FETCH.md) 自备。如实说明：构建开关尚未实现——缺自备文件时源码树编不过（只有 IMS 会被静默跳过）。
3. `build/apply-device-patches.py`（0001–0021），再用 `build/verify-product-variables.py` 校验。
4. `source build/envsetup.sh && lunch lineage_passport_m1_microg-m1-userdebug && m`，然后 `build/package-newm1.sh` 产出五个镜像（`boot_a`、三个 vbmeta、`super`），AVB 测试密钥签名。全新检出重建的可复现性：**未验证**。

**内核（4.19.321+「fb19」，GPL-2.0）：**

1. 源码与固定配置：配套仓库 **[guyiicn/passport-m1-kernel](https://github.com/guyiicn/passport-m1-kernel)**（`source/` 快照、`kernel.config` sha256 `06216e3f…`、KernelSU 内核侧 rsuntk/KernelSU `078583be`）。
2. 工具链：Android clang 12.0.5（`clang-r416183b`）+ LLD，GCC 4.9 binutils（路径在 AOSP `prebuilts/` 下），`ARCH=arm64 LLVM=1 LLVM_IAS=1 CROSS_COMPILE=aarch64-linux-gnu-`。
3. 把 `kernel.config` 复制为 `out/.config`，`make olddefconfig`，然后 `make -j"$(nproc)" Image.gz`。期望哈希：`Image.gz` sha256 `c86120c8…`（重建状态：**未验证**——fb19 为手工构建；脚本化等价物按内核仓库 `scripts/build-g0-gnu-fb16.sh` 的模式重建中）。
4. 内核 + 原厂 ramdisk 打包为 `boot_a`（sha256 `5917c6c8…`），由 ROM 仓库的 `build/build-images.sh` 完成；三个 vbmeta 镜像和 `super` 由同一步打包产出，AVB 测试密钥签名。

然后按 Agent 指南 1 刷写——并且永远不要跳过完整回读校验。


## 这个仓库提供什么

- `lineage_passport_m1_microg` 的 device tree、补丁与构建脚本。
- 面向终端 agent 和细心用户的刷机指南（[docs/flash-agent](docs/flash-agent/zh-CN.md)，[English](docs/flash-agent/en.md)），含故障案例目录。
- 与确切镜像哈希绑定的发布说明和验收清单。

## 还不是什么

- **不是已签名、可再分发的二进制发布。** 构建内嵌原厂 vendor 组件和 vendor IMS，再分发许可未解决；系统显示的 `release-keys` 标签不代表正式生产签名。构建前请自行合法获取这些组件。

## 硬件警告

新旧 M1 营销名相同，但 **DTBO/vendor 基线不同**。本仓库产物面向新 M1（`vbmeta_a` 携带新机 dtbo 摘要）。绝不能只凭营销型号或 USB ID 选包刷写。

## 刷机要点

只用原厂 SP Flash Tool + 原厂 DA，**Download Only**，只写五个 A 槽分区：`boot_a`、`vbmeta_a`、`vbmeta_system_a`、`vbmeta_vendor_a`、`super`。`super` 双槽共用，替换它可能改变逻辑 B 槽布局。五个分区完整回读、逐字节 `cmp` 加 SHA-256，且 PGPT 与本机基线一致，才可称为刷写成功。严禁 Format All / Firmware Upgrade；常规刷写绝不写 `preloader`、LK、`misc`、`seccfg`、校准/身份分区或 `userdata`。恢复出厂是单独授权的步骤。

完整流程、进度窗要求和停机条件见 [docs/flash-agent/zh-CN.md](docs/flash-agent/zh-CN.md)。

## r12-test 要点

- crDroid 16（Android 16），内核 4.19.321+（fb19），microG 服务 + Companion。
- **Fossify Messages** 1.10.3 作为干净首启默认短信应用（GPL-3.0）；AOSP 短信保留备用。
- 预装 **DAVx⁵** 4.5.24.1-ose 作为可选 CardDAV/CalDAV 同步工具（GPL-3.0）；不预设账号/授权/同步。
- 默认壁纸「Passport Noir 03」（手机照片 © Maurizio Pesce，CC BY 2.0，有修改；木纹 ambientCG Wood051，CC0 —— 非官方设计，无黑莓背书）。
- 经用户批准的策略，本候选对联通（carrierId 1436）**仅 LTE**；其它运营商不受影响。
- KernelSU（内核侧 rsuntk/KernelSU `078583be`；manager 为 tiann/KernelSU 的 CI 构建，首启安装到 `/data/app`）——root 与首启 ADB root **默认开启**（维护者决定，见已知限制）。
- 不兼容的旧短信库（vendor `user_version=670020`）以 fail-closed 方式原样保留到 `mmssms.db.legacy-<版本>/`，带 SHA-256 清单；**不自动导入**旧短信。

## 新增应用（相对原厂系统）

| 应用 | 包名 | 版本 | 角色 |
|---|---|---|---|
| microG Services | com.google.android.gms | 0.3.19.252432 | 开源 Play 服务替代（Apache-2.0） |
| microG Companion | com.android.vending | 0.3.19.52225 | 开源商店前端（Apache-2.0） |
| Aurora Store | com.aurora.store | 4.8.6 | 商店客户端（GPL-3.0+） |
| Droid-ify | com.looker.droidify | 0.7.8 | F-Droid 客户端（GPL-3.0+） |
| Obtainium | dev.imranr.obtainium.fdroid | 1.7.4 | 构建渠道安装器（GPL-3.0） |
| ntfy | io.heckel.ntfy | 1.25.2 | 推送/通知客户端（Apache-2.0） |
| Fossify Messages | org.fossify.messages | 1.10.3 | 干净首启**默认短信应用**，经产品 overlay 设置（GPL-3.0） |
| DAVx⁵ | at.bitfire.davdroid | 4.5.24.1-ose | 可选 CardDAV/CalDAV 同步；不预设任何账号（GPL-3.0） |
| KernelSU manager | me.weishu.kernelsu | v3.3.1-64-g6e2a78db | 首启安装到 `/data/app`（GPL-3.0） |

保留原厂/AOSP 侧：AOSP 短信（备用）、原厂派生并重签名的**黑莓输入法**（提供 Passport 单行栏）、Etar 和联系人。私测新增（自备，不在本仓库）：微信 8.0.80 及其平板自动化（wxpad、NeoZygisk、Vector）。来源、哈希与签名见 [`NOTICE.md`](NOTICE.md) 和 `device/passport/m1/prebuilt/*/SOURCES.md`。

## 硬件支持状态

以参考新 M1 实机为准；“已验证”指在本构建或 r11→r12 记录中实际观察到。未列出的项均未测试。

| 功能 | 状态 | 依据 |
|---|---|---|
| 屏幕 / 触摸 | ✅ 已验证 | r11/r12 正常使用与截图 |
| 物理键盘 v530 单行栏 | ✅ 已验证 | 运行审计与用户确认 |
| Wi-Fi | ✅ 已验证 | r11 运行审计 |
| USB 充电（单一场景） | ✅ 单次快照 | 仅图标/状态——**不声明快充** |
| 相机、蓝牙、传感器、GPS、音频 | ✅ 用户在本构建实测通过（2026-12-29 一日测试） | 机主报告正常工作 |
| **NFC** | ❌ **本机没有 NFC 硬件** | 无 NFC 控制器，请勿期待 NFC 功能 |
| 人脸解锁 | ✅ 重新录入后可用 | 用户实测；干净首启后需重新录入生物识别 |
| 键盘滑行输入（“飞字”） | ❌ 未实现 | 飞字/键盘滑行输入特性不在本构建中 |
| 移动数据 / VoLTE / 通话 / 双卡（移动×2） | ✅ 用户在本构建实测通过（2026-12-29 一日测试） | 移动双卡实测：通话、短信、数据正常 |
| 中国联通 | ✅ 仅 **LTE** 下工作 | 策略将联通（carrierId 1436）限制为 LTE；无联通 5G |
| 中国电信 | ❓ 未测试 | 无测试卡，不做支持声明 |
| 短信接收 | ✅ r11（用户+无线日志）；🔄 r12 重测中 | 一日测试进行中 |
| Google Pay / DRM-L1 / 银行 / SafetyNet 类检查 | ❌ 不支持声明 | microG 不等于 Google 认证 |
| OTA 更新 | ❌ 无 | 镜像需手动刷写 |

## 已知限制 / 如实说明

- SIM/通话/短信/移动数据全套验收进行中；在默认设置下所有声明的组合通过之前，本构建**不称**「插卡即用」。没有测试卡的组合不做支持声明。
- 设置「关于」页显示 内核版本「无法获取」；ADB 读取为 4.19.321+。供应商安全补丁显示原厂 2023-06 基线。
- microG 不等于 Google Play 认证：不承诺 Pay/Integrity/DRM/银行/推送。
- KernelSU root 与首启 ADB root **默认开启**（维护者 2026-12-29 决定；发布评审方建议关闭——分歧已记录）。请把 root 常开当作明确接受的安全风险；为他人构建时建议改为 opt-in。

## 专有组件

微信、原厂黑莓 IME APK、联发科 IMS、原厂 vendor/system 镜像是**第三方版权软件，不在本仓库**。`prebuilt/FETCH.md` 记录每个可获取组件（URL、SHA-256、签名者）及自备方法；文件缺失时相关集成开关默认关闭，开关开着而文件缺失时构建会明确报错。维护者可能另有一个**私有**镜像仓库供自己设备使用——它不是再分发渠道。

## 内核源码

内核（4.19.321+「fb19」，GPL-2.0，KernelSU 内核侧来自 rsuntk/KernelSU `078583be`）在配套仓库 **[guyiicn/passport-m1-kernel](https://github.com/guyiicn/passport-m1-kernel)** —— `boot_a` 中内核二进制的对应源码。

**相对原厂的内核升级：** 原机为 Linux **4.14.186**；本 ROM 运行 **4.19.321+（“fb19”）**——以小米 mt6877 `lineage-21` 4.19.321 基线（`e01b96d7…`）加本地改动（Truly ILI9881P 屏幕面板、Synaptics DSX 触摸、传感器、充电、panic/probe pstore 钩子、看门狗兼容、KernelSU UAPI-6 支持）。manager 与内核侧的搭配及重建状态见内核仓库；全新检出重建的可复现性**未验证**。

## 截图

| | |
|---|---|
| ![桌面](docs/images/passport-m1-desktop-20261229-123852.png) | ![关于设备](docs/images/passport-m1-r12test-version-20261229-132616.png) |
| ![Android 版本](docs/images/passport-m1-r12test-version-detail-20261229-132740.png) | ![构建信息](docs/images/passport-m1-r12test-kernel-build-20261229-132752.png) |

原尺寸原图与原厂 Recovery 截图在 [docs/images/](docs/images/SCREENSHOTS.md)。

## 验证

每个发布将 `SHA256SUMS`、AVB 链校验日志和完整回读记录绑定到对应 tag。当前候选见 [RELEASE_NOTES/](RELEASE_NOTES/)。

## 许可

设备树/构建代码：Apache-2.0（见 [LICENSE](LICENSE)）。内置 GPL 应用保留各自许可，全文随 [NOTICE.md](NOTICE.md) 发布。壁纸/照片署名见 [device/passport/m1/microg/wallpaper/](device/passport/m1/microg/wallpaper/)。
