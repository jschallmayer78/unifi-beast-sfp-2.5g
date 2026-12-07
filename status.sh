#!/bin/sh
set -eu
. /data/unifi-beast-sfp-2.5g/lib.sh
[ "$#" -eq 0 ] || fail 'Usage: status.sh'
platform
printf 'Kernel: '; uname -r
printf 'Device model: '; tr -d '\000' </proc/device-tree/model; printf '\n'
echo 'Read-only CPSS port 8 status (eth10 mapping checked against lagd configuration; CPSS device number not checked):'
raw=$(timeout 8 cpss-app-client --request '{"path":"ports/status/8"}') || fail 'CPSS status request failed or timed out.'
json=$(printf '%s\n' "$raw" | sed -n '/^[[:space:]]*{/,$p' | jq -e -s 'if length == 1 then .[0] else error("expected one response") end') || fail 'Malformed or ambiguous CPSS response.'
printf '%s\n' "$json" | jq -e -f /data/unifi-beast-sfp-2.5g/parse-status.jq || fail 'Unexpected or unsuccessful CPSS response.'
if command -v ethtool >/dev/null 2>&1; then ethtool eth10 || :; fi
