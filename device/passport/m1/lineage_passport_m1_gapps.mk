# Android16 crDroid system-side research port. Stock boot and vendor remain external inputs.
# GApps come from MindTheGapps below; disable only crDroid partner_gms selection.
WITH_GMS := false
$(call inherit-product, device/phh/treble/lineage_arm64_bgN4.mk)
$(call inherit-product, device/passport/m1/device.mk)

# Upstream detects only lineage_gsi_* names. This custom crDroid/Treble
# product uses Make-built images; do not enable the unrelated AOSP GSI image.
BUILDING_LINEAGE_GSI := true

PRODUCT_NAME := lineage_passport_m1_gapps
PRODUCT_DEVICE := m1
PRODUCT_BRAND := PASSPORT
PRODUCT_MODEL := PASSPORT-M1
PRODUCT_MANUFACTURER := PASSPORT

# Keep the 1440px square display below the common sw600 tablet breakpoint.
# product loads after the retained vendor defaults (354 dpi).
PRODUCT_CHARACTERISTICS := device
PRODUCT_PRODUCT_PROPERTIES := $(filter-out ro.sf.lcd_density=% persist.settings.large_screen_opt.enabled=% persist.sys.passport.rotation.use_accel=%,$(PRODUCT_PRODUCT_PROPERTIES))
PRODUCT_PRODUCT_PROPERTIES += \
    ro.sf.lcd_density=412 \
    persist.settings.large_screen_opt.enabled=false \
    persist.sys.passport.rotation.use_accel=true

# This hardware shipped with Android 12; do not inherit the generic GSI's
# synthetic launch API level when selecting compatibility defaults.
PRODUCT_SHIPPING_API_LEVEL := 31

# Stock first-stage fstab mounts product separately from system.
PRODUCT_BUILD_PRODUCT_IMAGE := true
PRODUCT_BUILD_SYSTEM_IMAGE := true
PRODUCT_BUILD_SYSTEM_EXT_IMAGE := false
PRODUCT_BUILD_VENDOR_IMAGE := false
PRODUCT_BUILD_BOOT_IMAGE := false
PRODUCT_BUILD_RECOVERY_IMAGE := false
PRODUCT_BUILD_SUPER_PARTITION := false

# Initial default selection only; framework policy must respect later user choices.
PRODUCT_SYSTEM_PROPERTIES += ro.passport.default_ime=com.blackberry.keyboard/com.blackberry.inputmethod.core.BlackBerryIME

# The retained Android 12 MTK HWC/DRM stack can race the kernel display resume and block
# indefinitely in its first drmModeAtomicCommit(). Delay only this device's OFF-to-ON call.
PRODUCT_SYSTEM_PROPERTIES += ro.surface_flinger.legacy_mtk_wake_delay_ms=500

# Certified identity presented only to com.google.android.gms.unstable
# (frameworks/base PassportGmsProps, patch 0008). Replace this file to rotate a revoked fingerprint.
PRODUCT_COPY_FILES += \
    vendor/certification/gms_certified_props.json:$(TARGET_COPY_OUT_SYSTEM)/etc/gms_certified_props.json
