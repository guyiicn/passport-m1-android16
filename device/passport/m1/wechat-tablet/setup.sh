#!/system/bin/sh
# SPDX-License-Identifier: Apache-2.0
set -eu

assets=/system/etc/passport/wechat-tablet
ksud=/data/adb/ksud
vector=/data/adb/modules/zygisk_vector/cli
wechat=com.tencent.mm
wxpad=cc.liujiale.wxpad
old_module=com.rarnu.wechatpad

if [ "$(getprop ro.product.system.model)" != PASSPORT-M1 ] ||
   [ "$(id -u)" != 0 ]; then
    echo 'Run on Passport-M1 with KernelSU root.' >&2
    exit 1
fi

stage_module() {
    id="$1"
    if [ -f "/data/adb/modules_update/$id/module.prop" ]; then
        return
    fi
    if [ ! -f "/data/adb/modules/$id/module.prop" ]; then
        "$ksud" module install "$2"
    elif [ -f "/data/adb/modules/$id/disable" ]; then
        "$ksud" module enable "$id"
    fi
}

case "${1:-}" in
    prepare)
        pm install --user 0 -r "$assets/wxpad.apk"
        stage_module zygisksu "$assets/NeoZygisk.zip"
        stage_module zygisk_vector "$assets/Vector.zip"
        echo 'Reboot, then run this script with activate.'
        ;;
    activate)
        if [ ! -f "$vector" ] ||
           ! pm path --user 0 "$wechat" | grep -q '^package:' ||
           ! pm path --user 0 "$wxpad" | grep -q '^package:'; then
            echo 'WeChat, wxpad and a running Vector installation are required.' >&2
            exit 1
        fi
        sh "$vector" status
        if pm path --user 0 "$old_module" | grep -q '^package:'; then
            sh "$vector" modules disable "$old_module"
        fi
        sh "$vector" modules enable "$wxpad"
        sh "$vector" scope set "$wxpad" "$wechat/0"
        sh "$vector" scope ls "$wxpad"
        am force-stop --user 0 "$wechat"
        ;;
    *)
        echo "Usage: $0 prepare|activate" >&2
        exit 2
        ;;
esac
