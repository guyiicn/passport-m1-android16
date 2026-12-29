#!/system/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Install KernelSU userspace (ksud + libadbroot) and enable the ADB Root feature without the Manager UI,
# matching what the user verified manually on r8 (Manager install + Settings > ADB Root).
# Idempotent; all state lives in /data, so a userdata wipe redoes it.
assets=/system/etc/passport/firstboot
state=/data/adb/passport-firstboot
log() { /system/bin/log -t PassportFirstBoot "ksu: $*"; echo "$(date '+%F %T') ksu: $*" >> "$state/firstboot.log"; }

[ "$(getprop ro.product.system.model)" = PASSPORT-M1 ] || exit 0
[ "$(id -u)" = 0 ] || exit 0
mkdir -p "$state"; chmod 0700 /data/adb "$state"

if [ ! -x /data/adb/ksud ] || ! cmp -s "$assets/ksud" /data/adb/ksud; then
    tmp=/data/adb/.passport-ksud.$$
    cp "$assets/ksud" "$tmp" && chmod 0755 "$tmp" &&
        "$tmp" install --libadbroot "$assets/libadbroot.so" >> "$state/firstboot.log" 2>&1
    rc=$?; rm -f "$tmp"
    log "ksud install rc=$rc"
fi
[ -x /data/adb/ksud ] || { log "ksud missing after install"; exit 1; }

if [ "$(/data/adb/ksud feature get adb_root 2>/dev/null | sed -n 's/^Value: //p')" != 1 ]; then
    /data/adb/ksud feature set adb_root 1 >> "$state/firstboot.log" 2>&1
    /data/adb/ksud feature save >> "$state/firstboot.log" 2>&1
    log "adb_root enabled rc=$?"
fi
exit 0
