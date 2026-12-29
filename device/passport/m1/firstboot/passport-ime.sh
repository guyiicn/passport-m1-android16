#!/system/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Every boot (init, u:r:ksu:s0 root): make the Passport keyboard IME match the ROM design.
#   default + enabled IME = BlackBerryIME
#   explicitly enabled subtypes = zh_CN_pinyin (1599191706) and zz/ABC (-1573262419)
#   selected subtype = one of those two (keeps the user's choice, else pinyin)
#   TCA8418 physical layout for both = keyboard_qwerty_zz (written by PassportKeyboardSync,
#   verified here from /data/system/input-manager-state.xml)
# Idempotent; bounded waits/retries; result in $state/ime.status and logcat tag PassportIme.
# All binder shell commands write to a pipe owned by this script: system_server may not use
# init's or /data/adb file descriptors (that is what broke r10's WeChat prepare step).

ime_id=com.blackberry.keyboard/com.blackberry.inputmethod.core.BlackBerryIME
ime_pkg=com.blackberry.keyboard
pinyin=1599191706
abc=-1573262419
layout=com.blackberry.keyboard/com.blackberry.inputmethod.inputdevice.InputDeviceReceiver/keyboard_qwerty_zz
state=/data/adb/passport-firstboot
status=$state/ime.status

[ "$(getprop ro.product.system.model)" = PASSPORT-M1 ] || exit 0
[ "$(id -u)" = 0 ] || exit 0
mkdir -p "$state"
exec </dev/null

finish() {
    printf '%s %s\n' "$(date '+%F %T')" "$1" > "$status"
    setprop sys.passport.ime.status "${1%% *}" 2>/dev/null
    echo "status $1"
}

# Poll a condition every $2 s, at most $1 s.
wait_for() { limit=$1; step=$2; n=0; while [ $n -lt "$limit" ]; do eval "$3" && return 0; sleep "$step"; n=$((n + step)); done; return 1; }

ime_section() { cmd input_method ime list -a 2>&1 | awk -v id="$ime_id:" '$0 == id {on=1; next} /^[^ ]/ {on=0} on'; }

# enabled_input_methods with BB present and both designed subtypes listed (others kept as is).
merge_enabled() {
    echo "$1" | awk -v id="$ime_id" -v a="$pinyin" -v b="$abc" 'BEGIN{RS=":"; ORS=""}
        { gsub(/\n/, ""); if ($0 == "" || $0 == "null") next
          n = split($0, f, ";")
          if (f[1] == id) { seen = 1; hp = 0; hb = 0
              for (i = 2; i <= n; i++) { if (f[i] == a) hp = 1; if (f[i] == b) hb = 1 }
              if (!hp) $0 = $0 ";" a; if (!hb) $0 = $0 ";" b }
          out = out (out == "" ? "" : ":") $0 }
        END { if (!seen) out = out (out == "" ? "" : ":") id ";" a ";" b; print out }'
}

has_subtypes() {
    echo "$1" | tr ':' '\n' | grep "^$ime_id;" | tr ';' '\n' > "$state/.ime.enabled"
    grep -qx -- "$pinyin" "$state/.ime.enabled" && grep -qx -- "$abc" "$state/.ime.enabled"
}

main() {
    echo "start boot_id=$(cat /proc/sys/kernel/random/boot_id 2>/dev/null)"
    # PackageManager has scanned the IME and IMMS answers shell commands.
    if ! wait_for 180 3 'cmd package path --user 0 $ime_pkg 2>/dev/null | grep -q ^package: &&
                        cmd input_method ime list -a -s 2>/dev/null | grep -qx "$ime_id"'; then
        finish "failed wait-services"; return 1
    fi
    sect=$(ime_section)
    for h in "$pinyin" "$abc"; do
        echo "$sect" | grep -qE -- "mSubtypeHashCode=$h( |$)" || { finish "failed subtype-missing $h"; return 1; }
    done

    try=1
    while [ $try -le 5 ]; do
        echo "attempt $try"
        prev_sel=$(settings get --user 0 secure selected_input_method_subtype 2>&1)
        cmd input_method ime enable --user 0 "$ime_id" 2>&1
        en=$(settings get --user 0 secure enabled_input_methods 2>&1)
        want=$(merge_enabled "$en")
        if [ "$want" != "$en" ]; then
            echo "enabled_input_methods: $en -> $want"
            settings put --user 0 secure enabled_input_methods "$want" 2>&1
        fi
        cmd input_method ime set --user 0 "$ime_id" 2>&1
        # ime set may pick a subtype from history; keep the user's designed choice, else pinyin.
        case "$prev_sel" in "$pinyin"|"$abc") sel=$prev_sel ;; *) sel=$pinyin ;; esac
        if [ "$(settings get --user 0 secure selected_input_method_subtype 2>&1)" != "$sel" ]; then
            echo "selected_input_method_subtype -> $sel"
            settings put --user 0 secure selected_input_method_subtype "$sel" 2>&1
        fi
        sleep 2
        def=$(settings get --user 0 secure default_input_method 2>&1)
        en=$(settings get --user 0 secure enabled_input_methods 2>&1)
        cur=$(settings get --user 0 secure selected_input_method_subtype 2>&1)
        bound=$(dumpsys input_method 2>&1 | grep -m1 -o "mSelectedMethodId=[^ ]*")
        echo "default=$def selected_subtype=$cur $bound"
        if [ "$def" = "$ime_id" ] && has_subtypes "$en" &&
           { [ "$cur" = "$pinyin" ] || [ "$cur" = "$abc" ]; } &&
           [ "$bound" = "mSelectedMethodId=$ime_id" ]; then
            break
        fi
        try=$((try + 1)); sleep 3
    done
    rm -f "$state/.ime.enabled"
    [ $try -le 5 ] || { finish "failed ime-settings"; return 1; }

    # PassportKeyboardSync persists one layout entry per enabled subtype; wait for both.
    key="subtypeHandle:$ime_id:subtype"
    if wait_for 120 5 'x=$(abx2xml /data/system/input-manager-state.xml - 2>/dev/null) &&
                       echo "$x" | grep -qF "$key:$pinyin\" layout=\"$layout\"" &&
                       echo "$x" | grep -qF "$key:$abc\" layout=\"$layout\""'; then
        finish "ok default=$ime_id subtypes=$pinyin,$abc selected=$cur layout=keyboard_qwerty_zz"
    else
        finish "failed layout-not-persisted"; return 1
    fi
}

main 2>&1 | while IFS= read -r line; do
    /system/bin/log -t PassportIme "$line"
    echo "$(date '+%F %T') ime: $line" >> "$state/firstboot.log"
done
