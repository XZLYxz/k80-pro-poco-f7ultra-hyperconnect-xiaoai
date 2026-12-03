#!/system/bin/sh
umask 077
MODDIR=${0%/*}
state() { echo "$1" > "$MODDIR/status"; }
active() { [ ! -e "$MODDIR/disable" ] && [ ! -e "$MODDIR/remove" ]; }
state WAITING_FOR_UNLOCK
i=0
while [ "$(getprop sys.boot_completed)" != 1 ] || [ "$(getprop sys.user.0.ce_available)" != true ]; do
 active || exit 0
 [ "$i" -ge 180 ] && { state UNLOCK_WAIT_TIMED_OUT_REBOOT_TO_RETRY; exit 1; }
 sleep 2; i=$((i+1))
done
active || exit 0
if [ "$(getprop ro.product.device)" != miro ] || [ "$(getprop ro.build.version.incremental)" != OS4.0.3.0.XOMMIXM ]; then
 touch "$MODDIR/disable"; state AUTO_DISABLED_ROM_MISMATCH; exit 1
fi
p=$(pm path com.miui.voiceassist)
if [ "$(sha256sum "${p#package:}" | cut -d' ' -f1)" != 4108e3871269139d36b22aec08921456b5ff8a8b663adabb39c085445a92f7c7 ]; then
 touch "$MODDIR/disable"; state AUTO_DISABLED_APK_MISMATCH; exit 1
fi
info=$(dumpsys package com.miui.voiceassist)
for permission in SET_ACTIVITY_WATCHER MEDIA_CONTENT_CONTROL WRITE_SECURE_SETTINGS STATUS_BAR STATUS_BAR_SERVICE INTERNAL_SYSTEM_WINDOW; do
 echo "$info" | grep -Fq "android.permission.$permission: granted=true" || { state REQUIRED_PERMISSION_MISSING; exit 1; }
done
CLI=/data/adb/lspd/cli
[ -f "$CLI" ] || { state DISPLAY_FRAMEWORK_CLI_MISSING; exit 1; }
enabled=$(sh "$CLI" modules ls --json)
echo "$enabled" | awk '/"PACKAGE": "local.xiaoai.displayfix"/ {f=1;next} f && /"STATUS":/ {ok=($0 ~ /"enabled"/);exit} END {if(!ok)exit 1}' || { state DISPLAY_FIX_DISABLED; exit 1; }
scope=$(sh "$CLI" scope ls local.xiaoai.displayfix --json)
[ "$(echo "$scope" | grep -c '"APP_PACKAGE"')" = 1 ] && echo "$scope" | grep -q '"APP_PACKAGE": "com.miui.voiceassist"' && echo "$scope" | grep -q '"USER_ID": 0' || { state DISPLAY_FIX_SCOPE_MISMATCH; exit 1; }
active || exit 0
if [ "$(cmd role get-role-holders --user 0 android.app.role.ASSISTANT)" != com.miui.voiceassist ]; then
 cmd role add-role-holder --user 0 android.app.role.ASSISTANT com.miui.voiceassist 0 || { state ROLE_SET_FAILED; exit 1; }
fi
if [ "$(settings get system long_press_power_key)" != launch_voice_assistant ]; then
 settings put system long_press_power_key launch_voice_assistant || { state KEY_SET_FAILED; exit 1; }
fi
if [ "$(cmd role get-role-holders --user 0 android.app.role.ASSISTANT)" = com.miui.voiceassist ] && [ "$(settings get system long_press_power_key)" = launch_voice_assistant ]; then
 state XIAOAI_ROLE_AND_POWER_KEY_READY
else
 state ROLE_OR_KEY_VERIFICATION_FAILED
 exit 1
fi
