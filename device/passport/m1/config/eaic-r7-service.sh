#!/system/bin/sh
# KernelSU late-start hook for Passport-M1 r7. The vendor partition stays read-only.
[ "$(getprop ro.product.device)" = m1 ] || exit 0
for attempt in $(seq 1 90); do
    [ "$(getprop sys.boot_completed)" = 1 ] && break
    sleep 1
done
[ "$(getprop sys.boot_completed)" = 1 ] || exit 0

nsenter -t 1 -m -- /system/bin/sh <<'SH'
set -eu
file=/vendor/lib64/libmtk-ril.so
phh=/mnt/phh/_vendor_lib64_libmtk-ril.so
original=f38bfe2bfedf2b16e6ce01a95bb5fd2fdcc6c60c3101102c56c7545d3bb8d649
patched=e3f8c85adc58ae7e22cb756e5fb8ed21bc31e9912d7adef8f0806143341e07d9
digest() {
    sha256sum "$1" | cut -d ' ' -f 1
}
[ "$(digest "$file")" = "$patched" ] || exit 0
[ "$(digest "$phh")" = "$patched" ] || exit 0
grep -q " /_vendor_lib64_libmtk-ril.so $file " /proc/self/mountinfo || exit 0
old_pid="$(pidof mtkfusionrild)"
[ -n "$old_pid" ] || exit 0
umount -l "$file"
if [ "$(digest "$file")" != "$original" ]; then
    mount -o bind "$phh" "$file"
    log -t PassportEaic "Unexpected underlying RIL, restored Treble mount"
    exit 1
fi
if ! setprop ctl.restart vendor.ril-daemon-mtk; then
    mount -o bind "$phh" "$file"
    log -t PassportEaic "Unable to restart RIL, restored Treble mount"
    exit 1
fi
log -t PassportEaic "Using verified factory EAIC setting after RIL restart"
SH
