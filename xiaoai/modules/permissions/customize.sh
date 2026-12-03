[ "$BOOTMODE" = true ] || abort 'Install using Magisk.'
[ "$(getprop ro.product.device)" = miro ] || abort 'Device mismatch.'
[ "$(getprop ro.build.version.incremental)" = OS4.0.3.0.XOMMIXM ] || abort 'ROM mismatch.'
set_perm_recursive "$MODPATH" 0 0 0755 0644
set_perm "$MODPATH/post-fs-data.sh" 0 0 0755
set_perm "$MODPATH/service.sh" 0 0 0755
ui_print 'Scoped permissions for platform-signed XiaoAi; reboot required.'
