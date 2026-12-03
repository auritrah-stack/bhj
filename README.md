# TWRP 11 device tree - Symphony Z35 (MT6765)

Build with `lunch twrp_Z35-eng && mka recoveryimage` (see `.github/workflows/build.yml`).
Output `recovery.img` is exactly 33554432 bytes (32 MiB), English-only UI.

Before flashing: `fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img`
then `fastboot flash recovery recovery.img`.

If decryption fails, copy `/vendor/app/mcRegistry/*` from the stock dump to
`recovery/root/vendor/app/mcRegistry/`.
