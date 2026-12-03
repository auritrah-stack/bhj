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
- /system, /vendor: stock images are full, journal-less, read-only ext4. TWRP
  now mounts them `ro` (a rw mount can't work -> EINVAL/EBUSY).
- /persist: init mounts it for Trustonic; TWRP's entry now points at the same
  mount point so it no longer tries a second mount (EBUSY).
- Trustonic: services get `seclabel u:r:recovery:s0` (fixes "no domain
  transition" for mcDriverDaemon), exec bits forced in init, /dev/mobicore*
  perms set, real /vendor/app bound in for the drbin/tabin files, vintf
  manifest added for keymaster/gatekeeper/tee HALs.
- TW_NO_USB_STORAGE added (no f_mass_storage lun on this kernel).
