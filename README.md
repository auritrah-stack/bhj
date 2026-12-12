# TWRP 11 device tree - Symphony Z35 (MT6765)

Build with `lunch twrp_Z35-eng && mka recoveryimage` (see `.github/workflows/build.yml`).
Output `recovery.img` must stay under 33554432 bytes (32 MiB), English-only UI.

Before flashing: `fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img`
then `fastboot flash recovery recovery.img`.

## Live device audit cross-check (2026-12-12)

- Device identity is Symphony Z35, board `v755`, platform `mt6765`, Android 11 / API 30, VNDK 30, and arm64. The device-tree platform, board name, model, brand, and build fingerprint match. `PRODUCT_MANUFACTURER` and the vendor security patch are now aligned with the live properties (`Symphony` and `2021-10-05`).
- The bootloader is unlocked (`ro.boot.flash.locked=0`, verified-boot state `orange`), while the live property still reports dm-verity `enforcing`.
- The physical recovery partition exists: `recovery` is `mmcblk0p2`, 32 MiB. `boot` is `mmcblk0p29`, also 32 MiB; `vendor_boot` is `mmcblk0p30`, 64 MiB. `super` is `mmcblk0p35`, 4 GiB. The configured recovery, boot, and super sizes match the partition table.
- Dynamic logical partitions are present for `system`, `vendor`, and `product`; all are ext4.
- Stock mounts `md_udc` (`mmcblk0p10`) at `/metadata`. A separate `metadata` partition (`mmcblk0p11`) exists but is not the block device mounted there. The recovery fstab correctly uses `md_udc`.
- The live `/metadata/vold/metadata_encryption` key directory exists. `/data` is ext4 and mounted with `inlinecrypt`; runtime crypto properties report file-based encryption, `aes-256-cts` filenames, and `ro.crypto.uses_fs_ioc_add_encryption_key=true`. The tree's data entry keeps the FBE v2 policy and points at the observed key directory.
- `persist` and `nvcfg` are ext4 and stock mounts them at `/mnt/vendor/persist` and `/mnt/vendor/nvcfg` with `nodelalloc,noauto_da_alloc,commit=1`. Recovery init now mirrors those options before starting the Trustonic chain.
- The registered filesystem list includes ext4 and vfat but not f2fs.
- USB audit facts: configfs is mounted at `/config`, the UDC is `musb-hdrc`, FunctionFS ADB is mounted at `/dev/usb-ffs/adb`, and the active ADB identity is VID:PID `0x0E8D:0x201C`. Legacy `/sys/class/android_usb` exposes `f_mtp`, `f_midi`, and `f_audio_source`. The audit did not enumerate `/config/usb_gadget/functions`, so support for configfs `mtp.gs0` and the `/dev/mtp_usb` node remains unverified. The earlier check of `/sys/kernel/config/usb_gadget` does not prove absence because configfs is mounted at `/config`.

## Trustonic chain

mobicore -> tee-1-1 -> keymaster -> gatekeeper (all `user root`, `seclabel u:r:recovery:s0`).
`/mnt/vendor/persist` and `/mnt/vendor/nvcfg` are mounted by init before `start mobicore`,
so the TWRP fstab uses those same mount points. The device VINTF manifest is in
`recovery/root/vendor/etc/vintf/`. The system-side VINTF files, if any, must be
framework manifests rather than duplicate device manifests.
`android.hidl.memory.token@1.0.so` (VNDK v30) is shipped in `recovery/root/system/lib64/`
and is intentionally NOT in `TW_RECOVERY_ADDITIONAL_RELINK_LIBRARY_FILES`.

## Trustonic binaries

`libMcGatekeeper.so` is already included at
`recovery/root/vendor/lib64/hw/libMcGatekeeper.so`; no additional pull is required.

## Build / validation status

GitHub Actions run #1 built an earlier revision successfully on 2026-12-11 and passed the
32 MiB size check. That run predates the current main revision; the later dispatch run was
cancelled. No successful CI build of the current revision or device-side TWRP flash/boot
test is recorded. Confirm configfs `mtp.gs0` and `/dev/mtp_usb` availability on-device
before treating recovery MTP as verified.
