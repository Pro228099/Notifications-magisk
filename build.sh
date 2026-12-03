#!/bin/sh
set -eu

ROOT=$(cd -- "$(dirname -- "$0")" && pwd)
VERSION=${1:-$(sed -n 's/^version=//p' "$ROOT/module/module.prop" | head -n 1)}
VERSION_CODE=${2:-$(sed -n 's/^versionCode=//p' "$ROOT/module/module.prop" | head -n 1)}

STAGE=$(mktemp -d)
cleanup() { rm -rf "$STAGE"; }
trap cleanup EXIT INT TERM

cp -R "$ROOT/module/." "$STAGE/"

sed "s/^version=.*/version=$VERSION/; s/^versionCode=.*/versionCode=$VERSION_CODE/" \
  "$STAGE/module.prop" >"$STAGE/module.prop.tmp"
mv "$STAGE/module.prop.tmp" "$STAGE/module.prop"

mkdir -p "$ROOT/dist"
OUT="$ROOT/dist/Notifications-magisk-$VERSION.zip"
rm -f "$OUT"

if command -v zip >/dev/null 2>&1; then
  (cd "$STAGE" && zip -qr "$OUT" .)
else
  python3 - "$STAGE" "$OUT" <<'PY'
import os
import sys
import zipfile

stage, out = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as zf:
    for root, dirs, files in os.walk(stage):
        dirs.sort()
        files.sort()
        for name in files:
            path = os.path.join(root, name)
            arc = os.path.relpath(path, stage)
            info = zipfile.ZipInfo(arc)
            mode = os.stat(path).st_mode & 0o777
            info.external_attr = (mode | 0o100000) << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            with open(path, 'rb') as src:
                zf.writestr(info, src.read())
PY
fi

[ -f "$OUT" ] || { echo "build failed: $OUT missing" >&2; exit 1; }

printf '%s\n' "$OUT"
