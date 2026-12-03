LOCAL_PATH := device/symphony/Z35

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Fastbootd (reboot to userspace fastboot, flash logical partitions)
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.0-impl-mock \
    fastbootd

# Keymaster / gatekeeper pieces that the vendor Trustonic HALs link against
PRODUCT_PACKAGES += \
    libkeymaster4 \
    libkeymaster41 \
    libpuresoftkeymasterdevice \
    libgatekeeper \
    libsoft_attestation_cert
