#!/usr/bin/env bash
# Fetch and verify the prebuilt APKs used by device/passport/m1.
# No binary is stored in git. Every file is checked by sha256, and every APK by its signing
# certificate (sha256) before it is placed in the device tree.
#
# Usage:
#   scripts/fetch-prebuilts.sh [--device-tree DIR] [--only foss|microg|kernelsu] [--verify-self-supplied]
#
# Needs: curl, sha256sum, unzip, apksigner (Android build-tools, or out/host/linux-x86/bin).
# KernelSU manager is downloaded from this project's own GitHub release. Set PASSPORT_RELEASE_BASE
# to that release's download URL (…/releases/download/<tag>) before fetching it.
set -euo pipefail

DT="device/passport/m1"
ONLY=""
VERIFY_SELF=0
while [ $# -gt 0 ]; do
  case "$1" in
    --device-tree) DT="$2"; shift 2 ;;
    --only) ONLY="$2"; shift 2 ;;
    --verify-self-supplied) VERIFY_SELF=1; shift ;;
    -h|--help) sed -n 2,12p "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

PB="$DT/prebuilt"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

die() { echo "ERROR: $*" >&2; exit 1; }
APKSIGNER="${APKSIGNER:-$(command -v apksigner || true)}"
[ -n "$APKSIGNER" ] || die "apksigner not found (set APKSIGNER=/path/to/apksigner)"

check_sha() { # file expected
  local got; got="$(sha256sum "$1" | cut -d' ' -f1)"
  [ "$got" = "$2" ] || die "sha256 mismatch for $1: got $got, want $2"
}
check_signer() { # apk expected-cert-sha256
  local got
  got="$("$APKSIGNER" verify --print-certs "$1" 2>/dev/null \
        | sed -n 's/^Signer #1 certificate SHA-256 digest: //p' | head -1)"
  [ "$got" = "$2" ] || die "signer mismatch for $1: got '${got:-none}', want $2"
}
fetch() { # dest sha signer url [fallback-url]
  local dest="$1" sha="$2" signer="$3"; shift 3
  if [ -f "$dest" ] && [ "$(sha256sum "$dest" | cut -d' ' -f1)" = "$sha" ]; then
    check_signer "$dest" "$signer"; echo "ok (present)  $dest"; return
  fi
  local out="$TMP/$(basename "$dest")" url ok=0
  for url in "$@"; do
    if curl -fL --retry 3 -o "$out" "$url"; then ok=1; break; fi
  done
  [ "$ok" = 1 ] || die "download failed for $dest"
  check_sha "$out" "$sha"
  check_signer "$out" "$signer"
  mkdir -p "$(dirname "$dest")"
  mv "$out" "$dest"
  echo "ok (fetched)  $dest"
}
fdroid() { # dest package versionCode sha signer
  fetch "$1" "$4" "$5" \
    "https://f-droid.org/repo/$2_$3.apk" \
    "https://f-droid.org/archive/$2_$3.apk"
}

if [ -z "$ONLY" ] || [ "$ONLY" = foss ]; then
  F="$PB/foss-apps"
  fdroid "$F/AuroraStore.apk"     com.aurora.store            78        83ead2873f1615e4ac87eafcba80dfb3f8c3969849f05faf1bcebeb9c1be2267 5c83c7672b929955dc0a1db89a5e6ae4389e2eae7ec939956041694e5815f532
  fdroid "$F/Droidify.apk"        com.looker.droidify         780       bb23d12e8b82a5cba906e61def49dc39c11468d2333633a72e107ca422e8f879 b4f1c8a81e4b9f6e02638e93bead56656502c21fb95c8d3ec93d0cdd1f6e0d3f
  fdroid "$F/Obtainium.apk"       dev.imranr.obtainium.fdroid 23623     fe6fdfec826f50cd565e5480ae051cc5883fc65ab2ec89f3b6fd949f2e8d6e1f b353601f6a1d5fd6603ae2f50be80cf301367b86b6ab8b1f66243da96cd57362
  fdroid "$F/Ntfy.apk"            io.heckel.ntfy              63        b4baa6f668bd57ad5df3b4e0e769165dcf25c5ee19fdb04f78077ee819616f2a 76e94d8e04706c5b99064c23210d8ca9910608abae8f3e972b41e388391646e0
  fdroid "$F/FossifyMessages.apk" org.fossify.messages        27        76cb0756d22fae9b8b24683d550d7391963b9b856d331dd536f74de8bf628674 affdb124d3f4720c2f98dbca9eacba0514fba4306e20a2786c861c3c0d6ff292
  fdroid "$F/DAVx5.apk"           at.bitfire.davdroid         405240100 613c687e3e69a07509aac20daabc3a30bb6cf5bdc40cdddb77ae310f10ae7b8c 8b48e676a6864967791783c1d8d0fc0dd6d2ce33e1fb36787793ecd086d44707
fi

if [ -z "$ONLY" ] || [ "$ONLY" = microg ]; then
  M="$PB/microg"
  MICROG_SIGNER=9bd06727e62796c0130eb6dab39b73157451582cbd138e86c468acc395d14165
  fetch "$M/GmsCore.apk" 9538d04e2a9dec0d4bc6bf1fdc6f10fa1d538633b5c2bef828f4225ab3fe2390 "$MICROG_SIGNER" \
    https://microg.org/fdroid/repo/com.google.android.gms-252432038.apk
  fetch "$M/MicrogCompanion.apk" 8d4cd000ea32321e6a26f5aa81781d38f9a245420a46061122564b7d284fc82e "$MICROG_SIGNER" \
    https://microg.org/fdroid/repo/com.android.vending-85222538.apk
  # Native libraries are stored compressed in GmsCore.apk; a bundled system app needs them
  # extracted next to the APK. Extract unchanged, then verify.
  mkdir -p "$M/lib/arm64"
  unzip -q -o -j "$M/GmsCore.apk" 'lib/arm64-v8a/*.so' -d "$M/lib/arm64"
  while read -r sha name; do check_sha "$M/lib/arm64/$name" "$sha"; done <<'EOF'
1f1a32b0e56469cfc2942bfdaa5cdcd009dea8926dba3a79370342dd011a3201 libconscrypt_gmscore_jni.so
06526d8e8ce75ce1f75beace0f7503d3a0f88f2b1d5606b019d56018859a8467 libcronet.102.0.5005.125.so
83269b3124a287fac36b17c9fb64beb398c83dad6677b19ce63cf80d09966fd7 libc++_shared.so
2ead62ff358ae3a9e9cb5b0278a1d5132a7b410288bc74add8f6356d668fdc39 libimage_processing_util_jni.so
aab48ec87844548193bfd65b14f9ea4187a3f758e09f52a036aafdc158037f9a libmapbox-gl.so
a9be317ba4d41ce7913817febf25d59c9585e50dfb3acee226f401d2016bf0d6 libopencv_java4.so
EOF
  echo "ok (extracted) $M/lib/arm64 (6 libraries)"
fi

if [ -z "$ONLY" ] || [ "$ONLY" = kernelsu ]; then
  KSU_APK_NAME=KernelSU_v3.3.1-64-g6e2a78db_32744-release.apk
  KSU_APK="$PB/$KSU_APK_NAME"
  if [ ! -f "$KSU_APK" ]; then
    [ -n "${PASSPORT_RELEASE_BASE:-}" ] || die "set PASSPORT_RELEASE_BASE to fetch the KernelSU manager"
  fi
  # 1) file sha256  2) signing certificate  3) only then extract
  fetch "$KSU_APK" 2ec0974e678e9175603cb30d889873867d9d92b3ccbbdc579ec0a2f67ef8e683 \
    c371061b19d8c7d7d6133c6a9bafe198fa944e50c1b31c9d8daa8d7f1fc2d2d6 \
    "${PASSPORT_RELEASE_BASE:-unset}/$KSU_APK_NAME"
  mkdir -p "$PB/ksu"
  unzip -q -o -j "$KSU_APK" lib/arm64-v8a/libksud.so lib/arm64-v8a/libadbroot.so -d "$TMP/ksu"
  check_sha "$TMP/ksu/libksud.so"   04023c9c9ff53d319e27c9f2da2e62e0713e8cc1e6a87a76b0de88294a53b186
  check_sha "$TMP/ksu/libadbroot.so" 95509b04fd40a1a860a2f21fa8e7d28c43af5b2ffdbe38b84b5d1d00060aa371
  mv "$TMP/ksu/libksud.so" "$PB/ksu/ksud"
  mv "$TMP/ksu/libadbroot.so" "$PB/ksu/libadbroot.so"
  echo "ok (extracted) $PB/ksu/ksud, $PB/ksu/libadbroot.so"
fi

if [ "$VERIFY_SELF" = 1 ]; then
  # Self-supplied files: this project does not distribute them. Only check what you put there.
  while read -r sha rel; do
    if [ -f "$DT/$rel" ]; then check_sha "$DT/$rel" "$sha"; echo "ok (self)     $rel"
    else echo "absent        $rel (its build switch stays off)"; fi
  done <<'EOF'
1dc26a58e20fa5d4dc3b979970993424cc536a07ef62f2550d06d8899bf5a01f prebuilt/ims/ImsService.apk
3b1198c59d1d42b59ce27b01340a0b9afc1741c791694cac7b31ac7a7b5d7d2c prebuilt/HarpocratLatinIME.apk
9d9b6c516e8e07e437c81485fde21fe13ce4f61b37d19e793fff40c71be39c0e prebuilt/wechat-tablet/wechat.apk
d7adbafd1873b836994f2dfdfedadbe903a86cccf0d21781e91e3b07a38dbb4d prebuilt/wechat-tablet/wxpad.apk
93a1425c67bb89f58a0dcb9fc823ec93f6472214f221e667a70b67c6a6e061a1 prebuilt/wechat-tablet/NeoZygisk-v2.4-289-release.zip
31c83bc75837e3282f74f0d3228cb683461e68b578af728ad211e2eee9fcafc0 prebuilt/wechat-tablet/Vector-v2.2-3119-Release.zip
EOF
fi
echo "done"
