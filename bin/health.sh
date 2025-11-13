#!/usr/bin/env bash
set -Eeuo pipefail
ok() { printf "%-22s %s\n" "$1" "OK"; }
bad(){ printf "%-22s %s\n" "$1" "FAIL"; exit 1; }

nc -z 127.0.0.1 "${SF_CORE_PORT:-8210}"  && ok "core:${SF_CORE_PORT}"  || bad "core:${SF_CORE_PORT}"
nc -z 127.0.0.1 "${SF_GATEWAY_PORT:-8213}" && ok "gateway:${SF_GATEWAY_PORT}" || bad "gateway:${SF_GATEWAY_PORT}"
