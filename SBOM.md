# SBOM points — v0.1.0-test (r12test-newm1)

[中文](#中文)

The machine-readable SBOM (`SBOM.spdx.json`, SPDX 2.3) is generated per release by `scripts/make-sbom.py` from the sources
below, not written by hand. This page lists what it must contain and the values for v0.1.0-test.

## 1. Source inputs

| Input | Pin |
|---|---|
| crDroid manifest | `crdroidandroid/android` `16.0` @ `7aeb04f96139aca17be68cb5ad91b3204136bf52` |
| Pinned source tree | `manifests/passport-m1.xml`, 1194 projects, AOSP `android-16.0.0_r4` |
| TrebleDroid patch set | `MisterZtr/LineageOS_gsi` @ `7bf212f449d1aa253ebc97b1ab3c4924be88effa`, filtered by `build/patch-catalog.json` |
| device/phh/treble | `TrebleDroid/device_phh_treble` @ `ad694645eb591f00b3acced10b546397812435ec` |
| Kernel | passport-m1-kernel: base `xiaomi-mediatek-devs/android_kernel_xiaomi_mt6877` `lineage-21` @ `e01b96d7bb9312eb87f88d0fba118c26a0fc3484` + Passport changes + KernelSU `rsuntk/KernelSU` @ `078583bef7ff723796f81fa46b073b5f33322fa4` |
| Kernel config / image | `.config` `06216e3fb27d71705abd4877173e42a16fa8e0a31b9dbb83f40cefd2c777e6e3`, `Image.gz` `c86120c87cfd68306198437e688e670f82df040cd1ac4c9ead862a6fc1a90197` |
| Kernel toolchain | Android clang 12.0.5 `r416183b` (build 7284624), LLD 12.0.5 |

## 2. Patches (file sha256, first 16 hex)

`0018` does not exist. `0008` is retired (reverse-applied for the microG product). `0005`/`0006` only
affect the legacy gapps product.

| Patch | sha256 |
|---|---|
| `passport/0001-default-stock-ime.patch` | `4f2f405aeb5400e5…` |
| `passport/0002-accelerometer-rotation.patch` | `3c318b8f231f7c9c…` |
| `passport/0003-settings-optional-default.patch` | `f0a0aece38f9c1c0…` |
| `passport/0004-passport-runtime-identity.patch` | `abd1d9dc7bd361a4…` |
| `passport/0005-gapps-latinime-library.patch` | `c04d5f05c69f03b2…` |
| `passport/0006-crdroid-google-sysconfig.patch` | `770d23c9f1dee0aa…` |
| `passport/0007-passport-mtk-wake-delay.patch` | `d9c8ad7a39863b4e…` |
| `passport/0008-passport-gms-certified-props.patch` | `345669c7c022fea1…` |
| `passport/0009-passport-drop-gamespace.patch` | `db98e06cd24cd0da…` |
| `passport/0010-passport-preserve-mtk-eaic.patch` | `079f31da43060df9…` |
| `passport/0011-passport-lights-hal-error-no-crash.patch` | `560d291ee5ac38a9…` |
| `passport/0012-passport-unicom-volte-carrier-config.patch` | `ea3486d533dc7029…` |
| `passport/0013-passport-no-reject-all-migration-from-stock.patch` | `af9b593b1b304ef9…` |
| `passport/0014-passport-china-mobile-volte-carrier-config.patch` | `498a643938699176…` |
| `passport/0015-passport-china-telecom-volte-carrier-config.patch` | `fd482efc9471199f…` |
| `passport/0016-passport-microg-signer-only-spoofing.patch` | `40a3280315c4712c…` |
| `passport/0017-passport-microg-no-google-sysconfig.patch` | `f9e61d2f3ce2208e…` |
| `passport/0019-passport-preserve-incompatible-sms-db.patch` | `032ef62e39e1c869…` |
| `passport/0020-passport-ims-registration-diagnostics.patch` | `b341ed33a3faad17…` |
| `passport/0021-passport-carrier-network-types-limit.patch` | `3e5b5463e98d5698…` |
| `upstream/0002-crdroid-bpf-map-compat.patch` | `0c471cbf0a3f0ca5…` |
| `upstream/0002-crdroid-reuse-backpressure-member.patch` | `94f9a3f0508c8581…` |
| `upstream/0004-crdroid-preserve-statusbar-customization.patch` | `41669cbf52d66c0c…` |
| `upstream/0005-crdroid-sf-persistent-toggles.patch` | `4fb9fbda4d20b6cf…` |
| `upstream/0007-netd-return-init-error.patch` | `4a204f51447714c8…` |
| `upstream/0013-crdroid-sf-backpressure.patch` | `41c74bd3c76354c8…` |
| `upstream/0020-crdroid-pickup-sensor.patch` | `8bf07435e1cc0285…` |
| `upstream/0031-crdroid-mtk-power-hints.patch` | `b9116ab34d4fda0a…` |
| `upstream/0037-crdroid-preserve-udfps-hooks.patch` | `bee757e1b8dfc0c5…` |
| `upstream/0042-crdroid-display-interface-context.patch` | `ff0c28aabba4db90…` |
| `upstream/kernel-restore-missing-configs.patch` | `c6858132c7e88264…` |
| `upstream/matrices-retain-existing-kernel-configs.patch` | `e9d76792c353b9b1…` |
| `upstream/settings-ssaid-keep-existing-null-guard.patch` | `df6624bc2f26aa08…` |
| `upstream/trebledroid--platform_frameworks_base--0029-Call-Samsung-s-ISehSysInputDev-to-report-screen-stat.patch` | `8863a0a54caeaaea…` |
| `upstream/trebledroid-staging--platform_device_phh_treble--0002-guard-goodix-sysfs-write-behind-existence-check.patch` | `bb207015f01ce51d…` |
| `upstream/trebledroid-staging--platform_device_phh_treble--0022-Disable-FUSE-BPF-on-devices-whose-kernels-lack-fuse-.patch` | `09f89ae0fbbd5099…` |
| `upstream/trebledroid-staging--platform_frameworks_av--0004-MediaProfiles-fall-back-to-defaults-when-XML-file-ca.patch` | `fe4a48eccb46dfec…` |

## 3. Bundled apps

Every APK: package, versionName/versionCode, file sha256, signer sha256, license, source URL and
tag/commit. Values: `device/passport/m1/prebuilt/FETCH.md` and `scripts/fetch-prebuilts.sh`.

## 4. Parts not built from source (listed by hash only, not distributed)

| Part | Where | Note |
|---|---|---|
| `vendor_a`, `system_b` | inside `super` | stock images of the new M1 unit |
| boot ramdisk | inside `boot_a` | stock, unchanged |
| MediaTek IMS, BlackBerry keyboard, WeChat, wxpad, NeoZygisk, Vector | self-supplied | hashes in `FETCH.md` |
| `dtbo` | not flashed | stock; its digest is bound into `vbmeta_a` |

## 5. Signing facts

- Platform and apps: public AOSP **test keys** (platform cert `c8a2e9bccf597c2fb6dc66bee293fc13f2fc47ec77bc6b2b0d52c11f51192ab8`), while the build tag reads `release-keys`.
- `boot_a`: chained with the AOSP testkey.
- `vbmeta_system`: private project key, not published.
- Fingerprint: `PASSPORT/lineage_passport_m1_microg/m1:16/BP4A.251205.006/eng.androi:userdebug/release-keys`.

## 6. Output images (v0.1.0-test = r12test-newm1)

| Image | sha256 |
|---|---|
| `boot_a.img` | `5917c6c8c8313d4dc36498ee9adee8d88aa7efc12b71b08ee56c5e82aeed5610` |
| `vbmeta_a.img` | `f664991b038ecb1de6c5827bc8bf3d9e07da43ceda5e5b30ebf0d758f340c8f7` |
| `vbmeta_system_a.img` | `95d2eacd5f99b013a9720cdbf5069446e5015aca5cac8c289606c6dd853d1950` |
| `vbmeta_vendor_a.img` | `0ecc06277fddb419f2d5f2bb0024e0fd0e7bc97b3237589d076a6a0148ea7d3b` |
| `super.img` | `11b5c33b3458f4bd938d29ff6ff18c07e8385cee46ba781cd6d322fe526ec8d0` |

These images are **not** distributed with v0.1.0-test (source-only release).

---

## 中文

机器可读的 SBOM（`SBOM.spdx.json`，SPDX 2.3）每次发布时由 `scripts/make-sbom.py` 从上述来源生成，不手写。本页列出它必须包含的内容和
v0.1.0-test 的具体值：

1. **源码输入**：crDroid manifest 提交、固定的 1194 个项目、TrebleDroid 补丁集和 device/phh/treble 的提交、
   内核基线提交、KernelSU 内核侧提交、内核 `.config` 和 `Image.gz` 哈希、内核工具链版本（见第 1 节表格）。
2. **补丁**：每个补丁文件的 sha256。`0018` 不存在；`0008` 已退役（microG 产品里反向撤掉）；`0005`/`0006` 只影响
   旧的 gapps 产品。
3. **预装应用**：每个 APK 的包名、版本、文件 sha256、签名 sha256、许可、源码地址和 tag/commit，值见 `FETCH.md`。
4. **不是从源码构建的部分**：super 里的原厂 `vendor_a`、`system_b`，`boot_a` 里的原厂 ramdisk，需自备的 MTK IMS、
   黑莓键盘、微信、wxpad、NeoZygisk、Vector，以及原厂 `dtbo`（其摘要绑定在 `vbmeta_a` 里）。只列哈希，不分发。
5. **签名事实**：平台和应用用公开的 AOSP 测试密钥，但构建标签写的是 `release-keys`；`boot_a` 用 AOSP testkey 链式
   校验；`vbmeta_system` 用不公开的项目私钥；指纹见第 5 节。
6. **输出镜像**：五个镜像的 sha256 见第 6 节。v0.1.0-test 只发源码，**不分发**这些镜像。
