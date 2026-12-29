#!/bin/bash
# Inside passport-m1-a16-builder; no device operations.
# Android envsetup/lunch reads optional unset shell variables (including TOP).
set -eo pipefail
cd /workspace
if pgrep -f '[r]epo/main.py.* sync ' >/dev/null; then
    echo 'Refusing build while source sync is live.' >&2
    exit 1
fi
test -s /cache/source-manifest-pinned.xml
test -s vendor/gapps/arm64/arm64-vendor.mk
(
    device_tree=/project/android16/device/passport/m1
    cd "$device_tree/prebuilt/wechat-tablet"
    sha256sum --strict -c "$device_tree/wechat-tablet/SHA256SUMS"
)
mkdir -p device/passport
cp -a /project/android16/device/passport/m1 device/passport/
mkdir -p device/passport/m1/keys
install -m 600 /project/android15/keys/vbmeta_system.pem device/passport/m1/keys/vbmeta_system.pem
install -m 644 device/passport/m1/config/skip_mount.cfg build/make/target/product/gsi/gsi_skip_mount.cfg
# Upstream generates a short random suffix with an intentional SIGPIPE from
# `cat /dev/urandom | ... | head`; use its normal shell semantics while loading.
set +o pipefail
source build/envsetup.sh
source vendor/lineage/vars/aosp_target_release
PASSPORT_PRODUCT="${PASSPORT_PRODUCT:-lineage_passport_m1_gapps}"
lunch "${PASSPORT_PRODUCT}-${aosp_target_release}-userdebug"
set -o pipefail
mkdir -p /cache/build-evidence
build/soong/soong_ui.bash --dumpvars-mode --vars='BUILDING_GSI BUILDING_LINEAGE_GSI TARGET_PRODUCT TARGET_DEVICE PLATFORM_VERSION PLATFORM_SDK_VERSION TARGET_ARCH TARGET_2ND_ARCH PRODUCT_SHIPPING_API_LEVEL TARGET_COPY_OUT_PRODUCT TARGET_COPY_OUT_SYSTEM_EXT BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE PRODUCT_BUILD_PRODUCT_IMAGE PRODUCT_BUILD_VENDOR_IMAGE PRODUCT_BUILD_BOOT_IMAGE BOARD_AVB_VBMETA_SYSTEM PRODUCT_PACKAGES WITH_GMS BOARD_SYSTEMIMAGE_PARTITION_SIZE PRODUCT_PRODUCT_PROPERTIES PRODUCT_SYSTEM_PROPERTIES' > /cache/build-evidence/build-variables.txt
python3 /project/android16/build/verify-product-variables.py /cache/build-evidence/build-variables.txt --product "$PASSPORT_PRODUCT" --out /cache/build-evidence/product-validation.json
if [[ "${1:-}" == '--check-only' ]]; then exit 0; fi
A16_JOBS="${A16_JOBS:-32}"
printf 'Android16 build parallelism: -j%s\n' "$A16_JOBS"
m -j"$A16_JOBS" systemimage productimage out/target/product/m1/vbmeta_system.img checkvintf
sha256sum out/target/product/m1/{system,product,vbmeta_system}.img > /cache/build-evidence/built-images.sha256
