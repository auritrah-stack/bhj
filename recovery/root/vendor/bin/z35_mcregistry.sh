#!/system/bin/sh
# Z35: make /vendor/app/mcRegistry (Trustonic drivers/TAs) available, then
# start the Trustonic daemon. Runs once from init.recovery.mt6765.rc.
LOG=/tmp/z35_mcregistry.log
exec >>$LOG 2>&1

if [ ! -d /vendor/app/mcRegistry ]; then
    # TWRP creates the logical-partition node a bit after init starts
    i=0
    while [ ! -e /dev/block/bootdevice/by-name/vendor ] && [ $i -lt 60 ]; do
        sleep 1
        i=$((i+1))
    done
    if [ -e /dev/block/bootdevice/by-name/vendor ]; then
        mkdir -p /mnt/vendor_real
        grep -q " /mnt/vendor_real " /proc/mounts || \
            mount -t ext4 -o ro /dev/block/bootdevice/by-name/vendor /mnt/vendor_real
        if [ -d /mnt/vendor_real/app ]; then
            mount -o bind /mnt/vendor_real/app /vendor/app
        fi
    else
        echo "vendor block node never appeared"
    fi
fi

ls /vendor/app/mcRegistry >/dev/null 2>&1 || echo "WARNING: /vendor/app/mcRegistry missing"
setprop ctl.start mobicore
