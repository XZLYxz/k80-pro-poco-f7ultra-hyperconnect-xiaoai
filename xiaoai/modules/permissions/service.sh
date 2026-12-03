#!/system/bin/sh
MODDIR=${0%/*}
i=0
while [ "$(getprop sys.boot_completed)" != 1 ]; do
 [ "$i" -ge 120 ] && { echo BOOT_NOT_COMPLETED > "$MODDIR/status"; exit 1; }
 sleep 2; i=$((i+1))
done
echo ALLOWLIST_MOUNTED_CHECK_APP_PERMISSIONS > "$MODDIR/status"
