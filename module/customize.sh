#!/system/bin/sh

if ! command -v ui_print >/dev/null 2>&1; then
  ui_print() { echo "$1"; }
fi

ui_print "- Notifications Scheduler"
ui_print "- Android API $(getprop ro.build.version.sdk 2>/dev/null)"

chmod 0755 "$MODPATH/service.sh" "$MODPATH/uninstall.sh" "$MODPATH/customize.sh" 2>/dev/null
chmod 0755 "$MODPATH/bin/ctl.sh" "$MODPATH/bin/scheduler.sh" 2>/dev/null
chmod 0644 "$MODPATH/module.prop" "$MODPATH/bin/lib.sh" 2>/dev/null
chmod 0644 "$MODPATH/webroot/index.html" "$MODPATH/webroot/style.css" "$MODPATH/webroot/app.js" 2>/dev/null

mkdir -p /data/adb/notifications_scheduler 2>/dev/null
chmod 700 /data/adb/notifications_scheduler 2>/dev/null

ui_print "- Config: /data/adb/notifications_scheduler/config"
ui_print "- Open the module WebUI in KsuWebUI"
ui_print "- Reboot to start the scheduler"
