# Passport-M1 flashing guide for Linux / WSL2 terminal agents

[简体中文](zh-CN.md) · **This is the official flashing guide of the repository.** Run it only on a supported Linux host; keep Verified Boot enabled.

## 1. Host and device support

- **Native Linux:** tested on Manjaro with SP Flash Tool 5.2152 and the original download agent for the handset. Prefer a direct USB port and reliable data cable.
- **WSL2:** no full write-and-readback run has been validated. Check Windows USB enumeration (for example, `usbipd list`) and guest enumeration (`lsusb`). Power-off can change the USB identity and disconnect passthrough. If the correct device cannot be monitored throughout the connection cycle, stop and use native Linux. Never experiment with reattachment during a write. WSL1 is outside this guide.
- **Hardware:** use the images and manifests published by this repository, not the marketing model or USB ID alone. Keep a matching authorized factory recovery set. Do not copy another handset's device-specific partitions.

## 2. Preflight and authorization

1. Confirm the unique handset, supported hardware variant, A slot, GPT geometry and recovery inputs. Verify sizes and SHA-256 of all expanded images, and validate the AVB chain. Audit both the scatter and XML. Make disk space for a complete readback; preserve old logs and use fresh output paths. Back up personal data and keep device-specific evidence local.
2. The only intended physical write set is **`boot_a`, `vbmeta_a`, `vbmeta_system_a`, `vbmeta_vendor_a`, `super`**. `super` is shared and replacing it may change its logical B-slot layout; disclose that before approval. Never write a separate B-slot partition, preloader, LK, GPT, calibration or identity partitions, `misc`, `seccfg`, FRP, RPMB or userdata as part of the flash.
3. Get consent for this exact image set. Use **Download Only**, not Format All or Firmware Upgrade. Flash permission does not authorize a factory reset. If the target, image set, permissions or rollback path is uncertain, stop before writing.

## 3. Connection and verification

1. **Open a user-visible progress window before arming the writer.** Show the current partition, separate **WRITE / READ / VERIFY** percentages, and time since the last change. Use a separate read-only observer and an exclusive writer lock. Closing the chat or observer must not stop the worker. Do not use a short host deadline that can kill an active transfer. Preserve the native SPFT log separately from the progress summary.
2. Start SPFT and confirm the native listener is scanning. If exactly one authorized, wired ADB target matches the expected, booted A-slot handset, send one normal ADB power-off command while SPFT is listening. If ADB is unavailable, ambiguous or only wireless, ask the user to power off and connect the correct handset. Do not start another worker.
3. Distinguish USB enumeration, BROM, `DA Connected` and actual write commands. If BROM appears without DA, stop and report the exact error; do not auto-retry. Once writing starts, do not unplug, reset or reattach USB. A transfer displaying 100% is not success; wait for `Download Succeeded`.
4. Wait for `Readback Succeeded`. Compare each of the five complete readbacks against its source using `cmp` and SHA-256, then compare PGPT against the same-unit baseline. Report PASS only after every comparison and a successful exit. An aborted readback is incomplete even if the phone boots afterward.
5. Record the exact firmware, boot completion, slot, Verified Boot, dm-verity, SELinux and root status. If needed and separately authorized, use the supported Recovery UI to reset the device **after verification**. Retained-data startup is not a clean-first-boot test.

## 4. Incident checklist

| Symptom | Evidence and safe response |
|---|---|
| `bad state` after returning to stock | A historical four-image restore omitted the vendor child vbmeta even though those four readbacks matched. Use a complete matching five-image set. A data wipe cannot repair mismatched signed images. |
| Half-written `super` and dm-verity alert | The first r11 run connected DA, transferred four small images, then stopped reporting near 3% of `super`. Later readback confirmed the four exact matches and a `super` mismatch. The last logged byte count is not a proven on-disk boundary. The cause of the interruption is unknown. Do not confuse later DA failures with the original run. |
| Warning remains after a verified r11 flash | The warning did persist after one byte-matched r11 rewrite. A signed factory restore later booted, and a subsequent complete original r11 flash also booted with enforcement enabled. This is one handset's recovery sequence, not a guarantee. Capture exact screen text and authorized read-only diagnostics; do not alter security records. |
| “DW”, “checksum” or metadata warning | Preserve the exact screen and SPFT text. One metadata-extension warning also occurred on successful runs. A USB or DA error alone is not a checksum failure. Read the partition, transfer, readback and exit markers. |
| No ADB; no USB; BROM without DA; unknown UFS section | Identify which stage failed. Save the original error and inspect host/port/cable, supported layout and original DA. If using WSL, check Windows and guest USB separately. Stop rather than guessing offsets, changing loaders or repeatedly retrying. |
| Power-off charging (KPOC) | No ADB is expected at a charging-only screen. Verify what the screen shows before calling it a boot loop or a failed flash. |
| “100%” followed by missing or stopped readback | Transfer completion, confirmed write, full readback, byte comparison and a successful boot are separate facts. Report the last completed stage and do not wipe. |
| Download Manager crashes after retaining data | The observed message was `Can't downgrade database from version 116 to 114`. Clearing only Download Manager app data restored provider queries. Explain loss of history and pending jobs, suggest backup and get separate permission. A live download still needs testing. |

## 5. r12-test field-test status (2026-12-29/31) and the kernel upgrade

**Kernel upgrade:** the handset shipped with Linux **4.14.186**; this ROM upgrades to **4.19.321+ (“fb19”)** — the Xiaomi mt6877 lineage-21 4.19.321 base plus Passport local changes (Truly ILI9881P panel, Synaptics DSX touch, TCA8418 keyboard, sensors, Passport charging, KernelSU UAPI-6 support). Corresponding source (GPL-2.0) is published at [passport-m1-kernel](https://github.com/guyiicn/passport-m1-kernel); the build script is being reconstructed and reproducibility from a fresh checkout is **not verified**. After the upgrade, display, touch, keyboard, Wi-Fi, camera, sensors, charging and standby/wake were field-tested working.



`r12test-newm1` completed a full flash, byte-verified readback, an authorized wipe and clean first boot on an M1 handset, followed by a day of field testing: dual China Mobile SIMs (both-direction audio, SMS, data) and China Unicom single SIM (calls, SMS, data, LTE-only) verified by the owner — no Unicom 5G claim; China Telecom untested. Display/touch, v530 keyboard bar, Wi-Fi, camera, Bluetooth, sensors, GPS, audio and face unlock (after re-enrollment) working; **no NFC hardware**; fly-typing not implemented; charging verified in one scenario only. Verified Boot green, dm-verity enforcing, wallpaper and version pages screenshot-verified. Still honest: Settings shows 内核版本 “无法获取” (4.19.321+ via ADB); vendor patch string is the stock 2023-06 baseline; microG is not Google certification — no Pay/Integrity/DRM/banking/push promises; legacy SMS DBs preserved, not imported; root and first-boot ADB root on by default (maintainer decision, reviewer disagreement recorded).

## 6. r12-test bundled apps and wallpaper (published with v0.1.0-test)

APK origins, signatures and licenses: `NOTICE.md` and `prebuilt/FETCH.md` in the repository root (published with v0.1.0-test; first-boot display and role behavior verified).

- **Fossify Messages 1.10.3**: clean-first-boot default SMS app via the product overlay (no ADB/root); AOSP Messaging kept as fallback. Legacy SMS databases preserved fail-closed, never auto-imported (patch 0019).
- **DAVx⁵ 4.5.24.1-ose**: optional CardDAV/CalDAV sync; nothing preconfigured; does not replace Contacts or Etar. Google sign-in happens on Google's page and may be refused; never bypass security warnings.
- **Passport Noir 03 (1440 × 1441)**: clean-first-boot default wallpaper via a static overlay; screenshot-verified framing. The lock screen is not set separately.
