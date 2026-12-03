[ "$BOOTMODE" = true ] || abort 'Install through Magisk.'
[ "$(getprop ro.product.device)" = miro ] || abort 'Device mismatch.'
[ "$(getprop ro.build.version.incremental)" = OS4.0.3.0.XOMMIXM ] || abort 'ROM mismatch.'
p=$(pm path com.miui.voiceassist)
[ "$(sha256sum "${p#package:}" | cut -d' ' -f1)" = 4108e3871269139d36b22aec08921456b5ff8a8b663adabb39c085445a92f7c7 ] || abort 'XiaoAi APK mismatch.'
set_perm_recursive "$MODPATH" 0 0 0755 0644
for f in service.sh action.sh restore.sh uninstall.sh; do set_perm "$MODPATH/$f" 0 0 0755; done
ui_print 'Persists XiaoAi role and power-key action after unlock. Does not launch voice capture.'
ui_print 'Action disables enforcement and restores the previous Google assistant mapping.'
