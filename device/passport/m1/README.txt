PASSPORT-M1 crDroid Android 16 product staging

Maintained source for device/passport/m1; see ../../../README.md and the
project's docs/CRDROID_ANDROID16_RESEARCH.md for current state and evidence.
This configuration has not yet passed the actual Android 16 build.

Base: official crDroid 16.0 plus reviewed TrebleDroid/MisterZtr compatibility
patches, including inline MindTheGapps baklava. Output: separate EXT4
system/product/vbmeta_system; system_ext is inside system. Preserve stock
kernel/boot/vendor and recovery assets. No physical flashing is authorized.

The container reads /project and copies the local ignored system-child AVB
key from /project/android15/keys/vbmeta_system.pem. Preserve this existing key;
it is not the original boot/vendor key. Android 15 locked/green boot does not
prove the Android 16 candidate boots. No generic vbmeta/super may be flashed.

The keyboard/ source is a GPL3 fork of xwtk KBSync adapted for TCA8418 and the
per-user/per-IME layout setter present in Android 15 and 16. Prebuilt IME is
a locally reconstructed stock BlackBerry APK candidate, version518, signed
with its matching AOSP platform test certificate. Original APK is retained in
Android15 device assets; APKs and signing materials are excluded from Git.
See android16/README.md for the original input hash and reproduction script.

Candidate layout/default-panel/Shift changes still require fresh-user,
Chinese/ABC, physical-key, focus and reboot validation. Do not ship by merely
checking APK presence or hardware properties. Default density must remain412.

Inherited Treble engineering SELinux/helper policy is not daily-use security
validation. Network BPF missing-map fallback paths also require separate UID
rules, Data Saver, VPN and accounting tests. Compile success does not prove
these functions or Google certification. App Root is a separate future task.
