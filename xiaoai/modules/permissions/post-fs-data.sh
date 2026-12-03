#!/system/bin/sh
MODDIR=${0%/*}
if [ "$(getprop ro.product.device)" != miro ] || [ "$(getprop ro.build.version.incremental)" != OS4.0.3.0.XOMMIXM ]; then
 touch "$MODDIR/disable"
 echo VERSION_MISMATCH > "$MODDIR/status"
fi
