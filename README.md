# TWRP 11 device tree - Symphony Z35 (MT6765)

Build with `lunch twrp_Z35-eng && mka recoveryimage` (see `.github/workflows/build.yml`).
Output `recovery.img` must stay under 33554432 bytes (32 MiB), English-only UI.

Before flashing: `fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img`
then `fastboot flash recovery recovery.img`.

## Verified facts (live stock Android + stock vendor fstab)
- `/metadata` is `md_udc` (mmcblk0p10, ext4). A separate `metadata` partition also exists but is not what stock mounts.
- `/data` is ext4, FBE v2 (`aes-256-xts:aes-256-cts:v2`), `keydirectory=/metadata/vold/metadata_encryption`. The kernel has no f2fs.
- super holds `system`, `vendor`, `product`.
- The kernel exposes configfs functions `mtp.gs0` and `ffs.adb` (no `ffs.mtp`), so MTP uses `/dev/mtp_usb` (`TW_MTP_DEVICE`).
- Crypto props set in `init.recovery.mt6765.rc`: `ro.product.first_api_level=30`,
  `ro.crypto.uses_fs_ioc_add_encryption_key=true`, `ro.crypto.volume.filenames_mode=aes-256-cts`.
  `ro.crypto.dm_default_key.options_format.version` must NOT be set.

## Trustonic chain
mobicore -> tee-1-1 -> keymaster -> gatekeeper (all `user root`, `seclabel u:r:recovery:s0`).
`/mnt/vendor/persist` and `/mnt/vendor/nvcfg` are mounted by init before `start mobicore`,
so the TWRP fstab uses those same mount points. VINTF manifest is in both
`recovery/root/vendor/etc/vintf/` and `recovery/root/system/etc/vintf/`.
`android.hidl.memory.token@1.0.so` (VNDK v30) is shipped in `recovery/root/system/lib64/`
and is intentionally NOT in `TW_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES`.

## Missing binary
`libMcGatekeeper.so` is not in the tree. Pull it from the phone:
`adb pull /vendor/lib64/hw/libMcGatekeeper.so recovery/root/vendor/lib64/hw/`

## Not verified
Nothing here has been built or flashed.
