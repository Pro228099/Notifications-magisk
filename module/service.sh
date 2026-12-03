#!/system/bin/sh

case "$0" in
  */*) MODDIR=${0%/*} ;;
  *) MODDIR=$(pwd) ;;
esac
MODDIR=$(cd "$MODDIR" 2>/dev/null && pwd)

. "$MODDIR/bin/lib.sh"
nss_init_dirs

if [ -f "$NSS_DATA_DIR/daemon.pid" ]; then
  pid=$(cat "$NSS_DATA_DIR/daemon.pid" 2>/dev/null)
  case "$pid" in
    ''|*[!0-9]*) ;;
    *)
      if nss_pid_is_scheduler "$pid"; then
        kill "$pid" 2>/dev/null
        sleep 1
      fi
      ;;
  esac
  rm -f "$NSS_DATA_DIR/daemon.pid"
fi

if command -v setsid >/dev/null 2>&1; then
  setsid sh "$MODDIR/bin/scheduler.sh" >>"$NSS_LOG" 2>&1 </dev/null &
elif command -v nohup >/dev/null 2>&1; then
  nohup sh "$MODDIR/bin/scheduler.sh" >>"$NSS_LOG" 2>&1 </dev/null &
else
  sh "$MODDIR/bin/scheduler.sh" >>"$NSS_LOG" 2>&1 </dev/null &
fi
