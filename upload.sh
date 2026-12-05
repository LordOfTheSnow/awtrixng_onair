#!/usr/bin/env bash
# Installs (or replaces) onair.be on the AWTRIX NG device and reports script errors.
#
# Settings come from environment variables, or from a .env file next to this
# script (see .env.example; .env is not committed):
#   AWTRIX_HOST  device hostname or IP (required), e.g. 192.168.1.50
#   APP_NAME     install name on the device (default: OnAir)
#   AWTRIX_AUTH  user:pass, only if the device has HTTP auth enabled
#
# Usage: ./upload.sh
#        AWTRIX_HOST=192.168.1.50 ./upload.sh
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
if [[ -f "$DIR/.env" ]]; then
  set -a
  # shellcheck source=/dev/null
  source "$DIR/.env"
  set +a
fi

HOST="${AWTRIX_HOST:?Set AWTRIX_HOST to the device hostname or IP (in the environment or in .env)}"
NAME="${APP_NAME:-OnAir}"
AUTH=()
[[ -n "${AWTRIX_AUTH:-}" ]] && AUTH=(-u "$AWTRIX_AUTH")

resp="$(curl -sS --fail-with-body "${AUTH[@]}" -X PUT \
  -H 'Content-Type: text/plain' \
  --data-binary @"$DIR/onair.be" \
  "http://$HOST/api/v1/apps/script/$NAME")"

python3 -c '
import json, sys
r = json.loads(sys.argv[1])
e = r.get("error")
if e:
    where = " line %s" % e["line"] if e.get("line") else ""
    hook = " in %s()" % e["hook"] if e.get("hook") else ""
    print("Installed, but the script has an error%s%s: %s" % (where, hook, e.get("message")))
    sys.exit(1)
print("Installed as %s, no errors." % r.get("name"))
' "$resp"
