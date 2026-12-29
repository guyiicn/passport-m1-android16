# Passport-M1 no-Google stack (r11). Included only by lineage_passport_m1_microg.mk.
PASSPORT_MICROG_PATH := device/passport/m1
PRODUCT_PACKAGES += \
    MicrogGmsCore \
    MicrogCompanion \
    AuroraStore \
    Droidify \
    Obtainium \
    Ntfy \
    FossifyMessages \
    PassportMicrogSmsOverlay \
    DAVx5 \
    PassportMicrogWallpaperOverlay

# Bundled system apps never extract JNI (PackageAbiHelperImpl.shouldExtractLibs), and the
# presigned GmsCore stores its libs compressed, so install the arm64 copies next to the APK.
PRODUCT_COPY_FILES += \
    $(foreach f,$(notdir $(wildcard $(PASSPORT_MICROG_PATH)/prebuilt/microg/lib/arm64/*.so)),\
        $(PASSPORT_MICROG_PATH)/prebuilt/microg/lib/arm64/$(f):$(TARGET_COPY_OUT_SYSTEM)/priv-app/MicrogGmsCore/lib/arm64/$(f)) \
    $(PASSPORT_MICROG_PATH)/microg/privapp-permissions-microg.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/privapp-permissions-microg.xml \
    $(PASSPORT_MICROG_PATH)/microg/sysconfig-microg.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/sysconfig/microg.xml
