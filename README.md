# TWRP 11 device tree - Symphony Z35 (MT6765)

Build with `lunch twrp_Z35-eng && mka recoveryimage` (see `.github/workflows/build.yml`).
Output `recovery.img` is exactly 33554432 bytes (32 MiB), English-only UI.

Before flashing: `fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img`
then `fastboot flash recovery recovery.img`.

If decryption fails, copy `/vendor/app/mcRegistry/*` from the stock dump to
`recovery/root/vendor/app/mcRegistry/`.

## Changes in this revision (from z35diag log)
- /data: fileencryption flag used `,` before keydirectory, so TWRP parsed the
  filename mode as `aes-256-cts:v2,keydirectory=...`. Now `;`-separated.
- /data not mounting, Internal Storage 0 MB: recovery is now told it runs on an
  Android 11 device (`ro.product.first_api_level=30`). Without it TWRP builds
  the FBEv2 metadata dm-default-key device with pre-Android-11 options and
  /data never mounts.
- MTP: TWRP 11 uses functionfs MTP. The tree now creates `functions/ffs.mtp`,
  mounts it at `/dev/usb-ffs/mtp`, and has `mtp`, `mtp,adb`, `adb` and
  `sideload` rules that attach the UDC and publish `sys.usb.state`
  (`init.recovery.usb.rc`).
- /system, /vendor: stock images are full, journal-less, read-only ext4. TWRP
  now mounts them `ro` (a rw mount can't work -> EINVAL/EBUSY).
- /persist: init mounts it for Trustonic; TWRP's entry now points at the same
  mount point so it no longer tries a second mount (EBUSY).
- Trustonic: services get `seclabel u:r:recovery:s0` (fixes "no domain
  transition" for mcDriverDaemon), exec bits forced in init, /dev/mobicore*
  perms set, vintf manifest added for keymaster/gatekeeper/tee HALs.
- Trustonic drivers: the 24 files of the stock `/vendor/app/mcRegistry` are now
  part of the ramdisk. The old `z35_mcregistry.sh` tried to mount the vendor
  partition from `/dev/block/bootdevice/by-name/vendor`; that path does not
  exist on this device and vendor is a logical (super) partition, so the
  drivers were never found and keymaster could not start.
- TW_NO_USB_STORAGE added (no f_mass_storage lun on this kernel).
