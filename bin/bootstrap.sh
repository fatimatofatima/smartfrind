#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="/opt/smartfrind"
APP="$ROOT/app"
VENV="$ROOT/venv"

python3 -m venv "$VENV"
"$VENV/bin/pip" install --upgrade pip wheel

# إذا فيه requirements.txt داخل الريبو انسخه
REQ=""
for f in requirements.txt reqs.txt app/requirements.txt; do
  [ -f "$f" ] && REQ="$f" && break
done
if [ -n "$REQ" ]; then
  "$VENV/bin/pip" install -r "$REQ"
fi

# حِمَاية مجلدات
chmod 750 "$ROOT" "$APP" "$ROOT/var" "$ROOT/logs"
echo "[done] bootstrap"
