# Passport-M1 — Android 16（非官方，实验性）

[English](README.md)

**状态：`r12-test-newm1`，首个公开测试候选 —— 本仓库只发布源码与文档，暂不发布 ROM 镜像。**

面向**新 M1 硬件变体**的 Android 16（crDroid 16，microG，无 Google 应用）构建。**保持 Verified Boot 开启**，不含任何绕过完整性告警的手段。

## 构建你自己的镜像（agent 指南）

本仓库不发布镜像；镜像由 agent（或你）从源码构建。需要一台约 500 GB 空闲空间的 64 位 Linux 主机：

1. **按固定版本同步 Android 源码树**：用 [`manifests/passport-m1.xml`](manifests/passport-m1.xml) 执行 `repo init` + `repo sync`（crDroid 16.0 manifest `7aeb04f9`、AOSP `android-16.0.0_r4`、1194 个项目，TrebleDroid 输入见 [`manifests/upstream-lock.json`](manifests/upstream-lock.json)）。不使用 git submodule。
2. **获取 FOSS 预编译 APK**：`PASSPORT_RELEASE_BASE=https://github.com/guyiicn/passport-m1-android16/releases/download/v0.1.0-test scripts/fetch-prebuilts.sh` —— 逐个校验文件 SHA-256 和 APK 签名证书，覆盖 microG/FOSS 全部 APK、microG 原生库和 KernelSU manager（`ksud`/`libadbroot.so` 从中提取）。放到 `device/passport/m1/prebuilt/`。
3. **自备第三方文件**（微信、黑莓 IME APK、联发科 IMS、wxpad、NeoZygisk/Vector，见 [`prebuilt/FETCH.md`](prebuilt/FETCH.md)）；`--verify-self-supplied` 会与本项目测试过的哈希比对。**如实说明：** 构建开关尚未实现——目前只有 IMS 在缺失时被静默跳过，没有这些文件源码树编不过。
4. **应用补丁**：`build/apply-device-patches.py`（0001–0021），再用 `build/verify-product-variables.py` 检查产品变量。
5. **构建打包**：lunch `lineage_passport_m1_microg-m1-userdebug`，执行 `m`，再用 `build/package-newm1.sh` 打包五个镜像（`boot_a`、`vbmeta_a`、`vbmeta_system_a`、`vbmeta_vendor_a`、`super`）。AVB 使用测试密钥签名；全新检出的可复现性**未验证**。

然后阅读下方刷机要点——并且永远不要跳过完整回读校验。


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

## 已知限制 / 如实说明

- SIM/通话/短信/移动数据全套验收进行中；在默认设置下所有声明的组合通过之前，本构建**不称**「插卡即用」。没有测试卡的组合不做支持声明。
- 设置「关于」页显示 内核版本「无法获取」；ADB 读取为 4.19.321+。供应商安全补丁显示原厂 2023-06 基线。
- microG 不等于 Google Play 认证：不承诺 Pay/Integrity/DRM/银行/推送。
- KernelSU root 与首启 ADB root **默认开启**（维护者 2026-12-29 决定；发布评审方建议关闭——分歧已记录）。请把 root 常开当作明确接受的安全风险；为他人构建时建议改为 opt-in。

## 专有组件

微信、原厂黑莓 IME APK、联发科 IMS、原厂 vendor/system 镜像是**第三方版权软件，不在本仓库**。`prebuilt/FETCH.md` 记录每个可获取组件（URL、SHA-256、签名者）及自备方法；文件缺失时相关集成开关默认关闭，开关开着而文件缺失时构建会明确报错。维护者可能另有一个**私有**镜像仓库供自己设备使用——它不是再分发渠道。

## 内核源码

内核（4.19.321+「fb19」，GPL-2.0，KernelSU 内核侧来自 rsuntk/KernelSU `078583be`）在配套仓库 **[guyiicn/passport-m1-kernel](https://github.com/guyiicn/passport-m1-kernel)** —— `boot_a` 中内核二进制的对应源码。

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
