include device/phh/treble/tdgsi_arm64_ab/BoardConfig.mk

# Keep spaces in the original Harpocrat hardware identification values.
# A property file avoids Make list splitting of "3 3row" / "1 qwerty".
TARGET_SYSTEM_PROP += device/passport/m1/config/keyboard-system.prop

# MT6877 stock kernel 4.14: use ext4, retain the inherited ARM32 runtime.
TARGET_NO_KERNEL := true
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += device/passport/m1/compatibility_matrix.xml
TARGET_COPY_OUT_PRODUCT := product
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_PRODUCTIMAGE_PARTITION_RESERVED_SIZE := 67108864
TARGET_COPY_OUT_SYSTEM_EXT := system/system_ext
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE :=

# Produce system/product first. Pack the measured 7 GiB super separately with
# untouched stock vendor and the original LP geometry; never use GSI defaults.
BOARD_SUPER_PARTITION_SIZE :=
BOARD_SUPER_PARTITION_GROUPS :=
BOARD_GSI_DYNAMIC_PARTITIONS_PARTITION_LIST :=
BOARD_GSI_DYNAMIC_PARTITIONS_SIZE :=

# Stock boot has its own key at rollback location 3. Do not regenerate it.
BOARD_AVB_BOOT_KEY_PATH :=
BOARD_AVB_BOOT_ALGORITHM :=
BOARD_AVB_BOOT_ROLLBACK_INDEX :=
BOARD_AVB_BOOT_ROLLBACK_INDEX_LOCATION :=

# A single new system child covers system+product at the stock chain location 2.
# Top-level vbmeta is assembled and verified offline against original children.
BOARD_AVB_SYSTEM_KEY_PATH :=
BOARD_AVB_SYSTEM_ALGORITHM :=
BOARD_AVB_SYSTEM_ROLLBACK_INDEX :=
BOARD_AVB_SYSTEM_ROLLBACK_INDEX_LOCATION :=
BOARD_AVB_VBMETA_SYSTEM := system product
PASSPORT_AVB_KEY_PATH ?= device/passport/m1/keys/vbmeta_system.pem
BOARD_AVB_VBMETA_SYSTEM_KEY_PATH := $(PASSPORT_AVB_KEY_PATH)
BOARD_AVB_VBMETA_SYSTEM_ALGORITHM := SHA256_RSA4096
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX := 0
BOARD_AVB_VBMETA_SYSTEM_ROLLBACK_INDEX_LOCATION := 2
BOARD_AVB_ROLLBACK_INDEX := 0

# The first engineering build inherits upstream GSI SELinux policy. Its
# phhsu_daemon domain is permissive and the parent bypasses neverallow checks;
# audit/replace that compatibility helper before calling this a daily-use ROM.

# Size system from actual content; do not inherit the generic 2GiB ceiling.
BOARD_SYSTEMIMAGE_PARTITION_SIZE :=
BOARD_SYSTEMIMAGE_PARTITION_RESERVED_SIZE := 67108864

# Use crDroid native GED implementation instead of adding duplicate Treble hooks.
$(call soong_config_set_bool,libgui,support_mtk_ged_kpi,true)
