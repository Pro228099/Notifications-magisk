#!/system/bin/sh

SELF_DIR=$(dirname "$0")
SELF_DIR=$(cd "$SELF_DIR" 2>/dev/null && pwd)

. "$SELF_DIR/lib.sh"
nss_init_dirs

cleanup() {
  rm -f "$NSS_DATA_DIR/daemon.pid" 2>/dev/null
  nss_log "scheduler stopped"
}
trap cleanup EXIT
trap 'exit 0' HUP INT TERM

printf '%s\n' "$$" >"$NSS_DATA_DIR/daemon.pid" 2>/dev/null
printf '%s\n' '-1000' >/proc/self/oom_score_adj 2>/dev/null
nss_log "scheduler started (pid $$, api $(nss_api))"

if command -v getprop >/dev/null 2>&1; then
  i=0
  while [ "$(getprop sys.boot_completed 2>/dev/null)" != 1 ]; do
    i=$((i + 1))
    [ "$i" -ge 180 ] && break
    sleep 2
  done
  sleep 5
fi

nss_log 'scheduler loop started'
while :; do
  nss_tick
  sleep 20
done
