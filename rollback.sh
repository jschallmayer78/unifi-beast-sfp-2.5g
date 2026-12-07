#!/bin/sh
set -eu
. /data/unifi-beast-sfp-2.5g/lib.sh
[ "$#" -ge 1 ] || fail 'Usage: rollback.sh --snapshot /data/unifi-beast-sfp-2.5g/state/before.NAME.json | --fallback-1g'
platform; lock
case "$1" in
 --fallback-1g) [ "$#" -eq 1 ] || fail 'Unexpected arguments'; target='{"mode":6,"speed":2,"fec":1}' ;;
 --snapshot)
    [ "$#" -eq 2 ] || fail 'Supply exactly one snapshot path.'
    case "$2" in "$STATE"/before.*.json) ;; *) fail 'Snapshot must be in the state directory.' ;; esac
    [ -f "$2" ] && [ ! -L "$2" ] || fail 'Snapshot missing or a symlink.'
    target=$(cat "$2")
    printf '%s' "$target" | jq -e '.port == 8 and ((.mode == 6 and .speed == 2 and .fec == 1) or (.mode == 55 and .speed == 5 and .fec == 1))' >/dev/null || fail 'Unsupported or invalid snapshot.' ;;
 *) fail 'Unknown option.' ;;
esac
current=$(read_port)
mode=$(printf '%s' "$target" | jq -r .mode); speed=$(printf '%s' "$target" | jq -r .speed); fec=$(printf '%s' "$target" | jq -r .fec)
if [ "$(printf '%s' "$current" | jq -r '[.mode,.speed,.fec]|join("/")')" = "$mode/$speed/$fec" ]; then echo 'Already in requested state; no change.'; exit 0; fi
preflight_response
snap=$(snapshot "$current"); echo "Saved pre-change snapshot: $snap"
echo 'WARNING: reconfiguring eth10 may briefly interrupt the active WAN.' >&2
send_state "$mode" "$speed" "$fec"
after=$(read_port)
printf '%s' "$after" | jq -e --argjson m "$mode" --argjson s "$speed" --argjson f "$fec" '.mode == $m and .speed == $s and .fec == $f' >/dev/null || fail 'Target state not confirmed; inspect status.'
echo 'Requested CPSS state confirmed; check link and connectivity.'
