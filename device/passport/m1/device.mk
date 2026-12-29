PASSPORT_DEVICE_PATH := device/passport/m1

PRODUCT_PACKAGES += PassportKeyboardSync HarpocratLatinIME PassportDisplayOverlay PassportKsuInstaller PassportWxPadApk

PRODUCT_COPY_FILES += \
    $(PASSPORT_DEVICE_PATH)/prebuilt/wechat-tablet/NeoZygisk-v2.4-289-release.zip:$(TARGET_COPY_OUT_SYSTEM)/etc/passport/wechat-tablet/NeoZygisk.zip \
    $(PASSPORT_DEVICE_PATH)/prebuilt/wechat-tablet/Vector-v2.2-3119-Release.zip:$(TARGET_COPY_OUT_SYSTEM)/etc/passport/wechat-tablet/Vector.zip \
    $(PASSPORT_DEVICE_PATH)/wechat-tablet/setup.sh:$(TARGET_COPY_OUT_SYSTEM)/etc/passport/wechat-tablet/setup.sh

# Clean-userdata first boot automation: KernelSU userspace + ADB Root, then WeChat tablet modules.
# ksud/libadbroot.so are byte-identical to lib/arm64-v8a/{libksud,libadbroot}.so of the bundled
# KernelSU Manager APK (see prebuilt/ksu/SHA256SUMS).
PRODUCT_COPY_FILES += \
    $(PASSPORT_DEVICE_PATH)/firstboot/passport-firstboot.rc:$(TARGET_COPY_OUT_SYSTEM)/etc/init/passport-firstboot.rc \
    $(PASSPORT_DEVICE_PATH)/firstboot/ksu-bootstrap.sh:$(TARGET_COPY_OUT_SYSTEM)/etc/passport/firstboot/ksu-bootstrap.sh \
    $(PASSPORT_DEVICE_PATH)/firstboot/wechat-auto.sh:$(TARGET_COPY_OUT_SYSTEM)/etc/passport/firstboot/wechat-auto.sh \
    $(PASSPORT_DEVICE_PATH)/firstboot/passport-ime.sh:$(TARGET_COPY_OUT_SYSTEM)/etc/passport/firstboot/passport-ime.sh \
    $(PASSPORT_DEVICE_PATH)/prebuilt/ksu/ksud:$(TARGET_COPY_OUT_SYSTEM)/etc/passport/firstboot/ksud \
    $(PASSPORT_DEVICE_PATH)/prebuilt/ksu/libadbroot.so:$(TARGET_COPY_OUT_SYSTEM)/etc/passport/firstboot/libadbroot.so

# Preserve the measured TCA8418 hardware layout; do not import Qualcomm trees.
PRODUCT_COPY_FILES += \
    $(PASSPORT_DEVICE_PATH)/input/tca8418.kl:$(TARGET_COPY_OUT_SYSTEM)/usr/keylayout/tca8418.kl \
    $(PASSPORT_DEVICE_PATH)/input/tca8418.kcm:$(TARGET_COPY_OUT_SYSTEM)/usr/keychars/tca8418.kcm \
    $(PASSPORT_DEVICE_PATH)/input/tca8418.idc:$(TARGET_COPY_OUT_SYSTEM)/usr/idc/tca8418.idc

# Stage the generated IMS APK and permission XML together for a test build.
passport_ims_path := $(PASSPORT_DEVICE_PATH)/prebuilt/ims
ifneq ($(wildcard $(passport_ims_path)/ImsService.apk),)
ifeq ($(wildcard $(passport_ims_path)/privapp-permissions-passport-ims.xml),)
$(error Passport IMS candidate is missing its privileged permission XML)
endif
PRODUCT_PACKAGES += PassportStockIms PassportImsFrameworkOverlay PassportImsPhoneOverlay passport-ims.rc
endif
