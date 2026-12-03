#!/system/bin/sh

case "$0" in
  */*) MODDIR=${0%/*} ;;
  *) MODDIR=/data/adb/modules/notifications_scheduler ;;
esac
MODDIR=$(cd "$MODDIR" 2>/dev/null && pwd)

DATA_DIR=/data/adb/notifications_scheduler
HAVE_LIB=0

if [ -f "$MODDIR/bin/lib.sh" ]; then
  . "$MODDIR/bin/lib.sh"
  HAVE_LIB=1
fi

if [ -f "$DATA_DIR/daemon.pid" ]; then
  pid=$(cat "$DATA_DIR/daemon.pid" 2>/dev/null)
  case "$pid" in
    ''|*[!0-9]*) ;;
    *)
      if [ "$HAVE_LIB" = 1 ]; then
        nss_pid_is_scheduler "$pid" && kill "$pid" 2>/dev/null
      else
        kill "$pid" 2>/dev/null
      fi
      ;;
  esac
  rm -f "$DATA_DIR/daemon.pid"
fi

if [ "$HAVE_LIB" = 1 ]; then
  nss_restore_all
fi

rm -rf "$DATA_DIR"
