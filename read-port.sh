#!/bin/sh
set -eu
. /data/unifi-beast-sfp-2.5g/lib.sh
[ "$#" -eq 0 ] || fail 'Unexpected arguments.'
platform
raw=$(timeout 8 cpss-app-client --request '{"path":"ports/status/8"}') || fail 'CPSS status request failed.'
json=$(printf '%s\n' "$raw" | sed -n '/^[[:space:]]*{/,$p' | jq -e -s 'if length == 1 then .[0] else error("expected one response") end') || fail 'Malformed or ambiguous response.'
printf '%s\n' "$json" | jq -e -c -f "$BASE/parse-port.jq"
