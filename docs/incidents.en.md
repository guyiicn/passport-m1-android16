# Incident catalog / 故障案例目录

Bilingual pairs: `incidents.en.md` (canonical) and `incidents.zh-CN.md`. Each entry: symptom, evidence (one tested handset unless stated), safe response. These are observations, not guarantees; no procedure here changes boot-security state.

## 1. `bad state` after a four-image stock restore / 回原厂后 `bad state`

- **Evidence:** an earlier stock restore wrote `boot_a`, `vbmeta_a`, `vbmeta_system_a` and one more image; all written bytes verified — but `vbmeta_vendor_a` was omitted. Device showed `bad state` and would not boot normally.
- **Response:** restore a complete matching five-image set (`boot_a`, `vbmeta_a`, `vbmeta_system_a`, `vbmeta_vendor_a`, `super`). A data wipe cannot repair mismatched or missing signed images.

## 2. Interrupted `super` write / `super` 半刷

- **Evidence:** first r11 flash reached DA, transferred four small partitions, last reported ~3% of `super`, then no further progress. Later full readback matched the four small images byte-for-byte and showed `super` mismatched. The on-disk boundary could not be proven from logs; the interruption cause was never established.
- **Response:** treat "last logged percentage" as unknown state. Re-flash the complete set with full readback verification. Do not boot-trust a half-written `super`; dm-verity alerts are expected.

## 3. Warning persisted after a verified rewrite / 整刷后告警仍存

- **Evidence:** after one byte-verified full r11 rewrite the boot warning still appeared. A later signed factory restore booted clean, and a subsequent complete r11 reflash also booted with `green` / `enforcing`. Sequence observed on a single handset.
- **Response:** capture the exact on-screen text, use supported read-only diagnostics, keep Verified Boot on. One handset's recovery sequence is not a recipe; never suppress integrity checks.

## 4. "DW" / checksum / metadata warnings / 校验与元数据提示误读

- **Evidence:** one metadata-extension warning also appeared during transfers that ultimately succeeded. A generic DA/USB error is not a checksum verdict.
- **Response:** preserve the exact SPFT and screen text; check partition-write lines, `Download Succeeded`, `Readback Succeeded`, and final `cmp`/SHA-256 results before believing corruption.

## 5. No serial port / BROM without DA / 无串口、BROM 无 DA

- **Evidence:** `ttyACM0` appears only after the bootloader re-enumerates; SPFT logs show `Scanning USB port` then `BROM connected` then `DA Connected`. BROM without DA means the download agent did not start.
- **Response:** stop and report; do not auto-retry or re-seat USB during a write. Verify cable/port, use the original `MTK_AllInOne_DA.bin`, start the listener before powering the device off.

## 6. Power-off charging (KPOC) / 关机充电画面

- **Evidence:** power-off charging shows no ADB and re-enumerates USB; this is normal, not a boot loop.
- **Response:** verify what the screen actually shows before calling it a failed flash. Use the single authorized ADB power-off handoff only when SPFT is confirmed listening.

## 7. "100%" is not success / 传输 100% 不等于成功

- **Evidence:** transmission percent, `Download Succeeded`, `Readback Succeeded`, per-image `cmp`/SHA-256, and a verified boot are five separate facts; incidents 2 and 3 all involved a "100%" display at some stage.
- **Response:** report the last completed stage; keep the full native SPFT log; never infer success from a frozen UI.

## 8. DownloadProvider schema downgrade / 下载管理器数据库降级

- **Evidence:** `Can't downgrade database from version 116 to 114` crashed the provider on retained-data boots (r7 era). Clearing only DownloadProvider app data restored queries; queue history was lost.
- **Response:** back up first, get separate consent, clear only that app's data. Re-test an actual network download afterwards.

## 9. SMS database `670020` → 70 / 短信库版本冲突

- **Evidence:** vendor-era `mmssms.db` (CE+DE, `user_version=670020`) is not schema-compatible with AOSP 70; opening it breaks every SMS app ("Can't downgrade database"). r12-test patch `0019` preserves the original files fail-closed into `mmssms.db.legacy-<ver>/` with SHA-256 manifests, then creates a fresh v70 database; old messages are not auto-imported.
- **Response:** never lower `user_version` or reuse the vendor schema. Keep backups outside any repository.

## 10. KernelSU manager / RKSU pairing / 两个 KernelSU 项目搭配

- **Evidence:** kernel side uses rsuntk/KernelSU (`078583be`, UAPI 6); the bundled manager is a tiann/KernelSU CI build (`v3.3.1-64-g6e2a78db`, versionCode 32744) newer than its official release, installed at first boot into `/data/app` (the kernel only recognizes the manager there). Both hashes are pinned; they were tested together.
- **Response:** keep the pairing; `ksud`/`libadbroot.so` must be extracted from the same verified APK.

## 11. Settings shows 内核版本 “无法获取” / 设置页内核版本无法获取

- **Evidence:** on r12-test the About → Android version page shows "无法获取" for kernel, while ADB reads `4.19.321+`.
- **Response:** cosmetic Settings bug; verify kernels via ADB. Tracked for a later build.

## 12. Charging-type claims / 充电类型声明

- **Evidence:** `USB_CDP` appeared as a `real_type` in logs; framework reads `type`, so no charging fix is claimed. One USB charging snapshot passed; no fast-charge or Health-HAL claims.
- **Response:** do not publish charging-speed promises without a charger matrix.

## 13. Face unlock unavailable after clean boot / 清数据后人脸解锁不可用

- **Evidence:** after the authorized wipe, face unlock failed ("无法识别人脸") until the PIN was re-trained; ADB cannot bypass a secure keyguard and must not try.
- **Response:** unlock manually; never ask an agent to enter PINs. Document that biometrics must be re-enrolled after a clean boot.

## 14. Root and ADB-root defaults / root 与 ADB root 默认值

- **Evidence:** this build ships with KernelSU root and first-boot ADB root **enabled by the maintainer's explicit decision (2026-12-29)**; the release reviewer recommended off and the disagreement is recorded. Precision: `ro.adb.secure=1`, so a new computer must still be accepted once on the phone screen before it gets a password-less root shell.
- **Response:** if you build for others, treat always-on root as a deliberate security decision and say so in your release notes; prefer opt-in flags for third parties.
