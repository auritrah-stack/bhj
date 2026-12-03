#
# twrp_Z35.mk - Symphony Z35 (mt6765) - TWRP
#

# 64-bit (BoardConfig.mk defines no 2nd arch, so only arm64 is built).
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# TWRP common config
$(call inherit-product, vendor/twrp/config/common.mk)

# Device config
$(call inherit-product, device/symphony/Z35/device.mk)

# Dynamic partitions (required for the BOARD_SUPER_* settings to take effect)
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Device identity
PRODUCT_DEVICE := Z35
PRODUCT_NAME := twrp_Z35
PRODUCT_BRAND := Symphony
PRODUCT_MODEL := Z35
PRODUCT_MANUFACTURER := symphony
PRODUCT_PLATFORM := mt6765

# Copy these from the stock build.prop (ro.build.description / ro.build.fingerprint)
PRODUCT_BUILD_PROP_OVERRIDES += \
    PRIVATE_BUILD_DESC="full_v755-user 11 RP1A.200720.011 12327111 release-keys"

BUILD_FINGERPRINT := Symphony/Z35/Z35:11/RP1A.200720.011/12327111:user/release-keys
