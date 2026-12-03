#!/system/bin/sh
# Recorded before this device's assistant experiment: Google + launch_google_search.
if [ -n "$(pm path com.google.android.googlequicksearchbox 2>/dev/null)" ]; then
 cmd role add-role-holder --user 0 android.app.role.ASSISTANT com.google.android.googlequicksearchbox 0
fi
settings put system long_press_power_key launch_google_search
