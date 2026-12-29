# Passport-M1 flashing guide for Linux / WSL2 terminal agents

[简体中文](zh-CN.md) · **Local draft, not a release authorization.** Use only release-specific manifests, authorized tools and signed firmware. Keep Verified Boot enabled.

## 1. Host and device support

- **Native Linux:** tested on Manjaro with SP Flash Tool 5.2152 and the original download agent for the handset. Prefer a direct USB port and reliable data cable.
- **WSL2:** no full write-and-readback run has been validated. Check Windows USB enumeration (for example, `usbipd list`) and guest enumeration (`lsusb`). Power-off can change the USB identity and disconnect passthrough. If the correct device cannot be monitored throughout the connection cycle, stop and use native Linux. Never experiment with reattachment during a write. WSL1 is outside this guide.
- **Hardware:** match the device variant and signed release manifest, not the marketing model or USB ID alone. The tested old and new M1 units have different DTBO/vendor baselines. Use a matching authorized factory recovery set. Do not copy another handset's device-specific partitions.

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

## 5. r11 runtime limits

The original r11 booted on the tested new M1 after a complete verified flash. This is not release qualification. microG compatibility packages are not Google Play certification; do not promise Google Pay, Integrity, DRM, banking, application logins or push. BlackBerry v530 was verified as the r11 input configuration, not as a visually tested one-row panel in every situation; v532's three-row layout is not the target. WeChat activation was observed with retained data, not QR login or a clean start. SIM / IMS / calls / SMS / mobile data are pending. One USB charging snapshot passed; that is not a fast-charging or Health HAL fallback claim.

## 6. r12-test microG candidate: bundled apps, wallpaper and first boot

**Added to source only; not yet built, flashed or validated.** See the [bilingual third-party app notice](../../android16/build/microg/THIRD_PARTY_APPS_NOTICE.md) for the original APK sources, corresponding source code, signatures and license requirements. Apply these checks to the exact built candidate before release.

- **Fossify Messages 1.10.3** is intended to be the default SMS app on a clean boot. Confirm that Android assigns the SMS role without ADB/root setup and that a retained-data upgrade preserves the user's existing choice. AOSP Messaging remains available as a fallback. The app change does not migrate the old SMS database; validate preservation and migration separately.
- **DAVx⁵ 4.5.24.1-ose** is an optional, non-privileged CardDAV/CalDAV sync tool from F-Droid. It does not replace the system Contacts app or Etar Calendar. Verify that the APK in the image matches the documented hash and original signer, that no DAVx⁵ account, OAuth grant, sync or app permissions are preconfigured on clean boot, and that a retained-data upgrade preserves an existing same-signer installation's accounts and settings.
- To try Google sync, open DAVx⁵, choose **+ → Google Contacts / Calendar**, sign in yourself on Google's official page, and enable only the address books or calendars you want. Do not bypass security warnings. Google may refuse OAuth authorization, Google contact labels do not sync, and successful Google sync has not been verified on this candidate. A manual sync result is not a release guarantee.
- **Passport Noir 03 (1440 × 1441)** is the proposed clean-first-boot Home wallpaper, supplied by a static overlay rather than a first-boot script. Verify that all three image resources match the approved JPEG, then check framing during Home page swipes, opening the app drawer, rotation and small/large display sizes; the phone in the lower right must stay in frame without stretching. The ROM does not set a separate lock-screen image; record what Android shows. On a retained-data upgrade, verify that previously chosen Home and lock-screen wallpapers are preserved. Include the attribution and license links from the notice with any distributed build.
