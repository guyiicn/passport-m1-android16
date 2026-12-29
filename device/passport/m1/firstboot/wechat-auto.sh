#!/system/bin/sh
# SPDX-License-Identifier: Apache-2.0
# After a clean userdata: run setup.sh prepare, reboot exactly once, then setup.sh activate.
setup=/system/etc/passport/wechat-tablet/setup.sh
state=/data/adb/passport-firstboot
vector=/data/adb/modules/zygisk_vector/cli
log() { /system/bin/log -t PassportFirstBoot "wechat: $*"; echo "$(date '+%F %T') wechat: $*" >> "$state/firstboot.log"; }
# pm/cmd hand their stdout/stderr fds to system_server; it may use a pipe from this script but
# not an fd to a /data/adb file (r10: "Failure calling service package: Failed transaction").
run_logged() { rm -f "$state/.rc"; "$@" 2>&1 | while IFS= read -r l; do echo "$l" >> "$state/firstboot.log"; done; return "$(cat "$state/.rc" 2>/dev/null || echo 1)"; }
wait_for() { limit=$1; n=0; while [ $n -lt "$limit" ]; do eval "$2" && return 0; sleep 5; n=$((n + 5)); done; return 1; }
# PackageManager is usable only when the package service answers a real query.
pm_ready() { [ "$(getprop sys.boot_completed)" = 1 ] && cmd package list packages android 2>/dev/null | grep -q '^package:android$'; }
# Bounded retries: wait for PackageManager before every attempt, 3 attempts, 20 s apart.
with_retries() {
    step=$1; shift; i=1
    while [ $i -le 3 ]; do
        if ! wait_for 120 pm_ready; then
            log "$step attempt $i: PackageManager not ready after 120 s"
        elif run_logged "$@"; then
            return 0
        else
            log "$step attempt $i failed"
        fi
        i=$((i + 1)); [ $i -le 3 ] && sleep 20
    done
    return 1
}

[ "$(getprop ro.product.system.model)" = PASSPORT-M1 ] || exit 0
[ "$(id -u)" = 0 ] || exit 0
mkdir -p "$state"
exec </dev/null
[ -f "$state/wechat.done" ] && exit 0
[ -f "$state/wechat.failed" ] && exit 0

wait_for 120 '[ -x /data/adb/ksud ]' || { log "no ksud"; exit 1; }
# Official WeChat is installed by PassportKsuInstaller on BOOT_COMPLETED.
wait_for 600 'pm path --user 0 com.tencent.mm 2>/dev/null | grep -q ^package:' || { log "WeChat not installed"; exit 1; }

if [ ! -f "$state/wechat.prepared" ]; then
    if with_retries prepare sh -c 'sh "$1" prepare; echo $? > "$2/.rc"' sh "$setup" "$state"; then
        touch "$state/wechat.prepared"; log "prepared"
    else
        touch "$state/wechat.failed"; log "prepare failed after 3 attempts; stopping"; exit 1
    fi
fi

if [ ! -f "$state/wechat.rebooted" ]; then
    touch "$state/wechat.rebooted"; sync
    log "rebooting once to load NeoZygisk/Vector"
    svc power reboot passport-firstboot || reboot
    exit 0
fi

if wait_for 300 "[ -f $vector ] && sh $vector status >/dev/null 2>&1" &&
   with_retries activate sh -c 'sh "$1" activate; echo $? > "$2/.rc"' sh "$setup" "$state"; then
    touch "$state/wechat.done"; log "activated"
else
    # Never loop reboots: one automatic reboot only, then stop and report.
    touch "$state/wechat.failed"; log "activate failed after the single reboot"
fi
