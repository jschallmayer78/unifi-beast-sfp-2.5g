#!/bin/sh
set -eu
. /data/unifi-beast-sfp-2.5g/lib.sh
[ "$#" -eq 1 ] && [ "$1" = --apply ] || fail 'Usage: force-sfp-2.5g.sh --apply (may interrupt WAN)'
platform; lock
# Bounded read-only readiness; each read has its own timeout.
n=0
while :; do
    if current=$(read_port 2>/dev/null); then break; fi
    n=$((n+1)); [ "$n" -lt 6 ] || fail 'Port not ready or adapter not verified; no changes made.'
    sleep 2
done
if printf '%s' "$current" | jq -e '.mode == 55 and .speed == 5 and .fec == 1' >/dev/null; then
    echo 'Already 55/5/1; no change and no rollback state fabricated.'; exit 0
fi
preflight_response
snap=$(snapshot "$current")
echo "Saved pre-change snapshot: $snap"
echo 'WARNING: reconfiguring eth10 may briefly interrupt the active WAN.' >&2
send_state 55 5 1
after=$(read_port) || fail 'Cannot verify resulting port state.'
printf '%s' "$after" | jq -e '.mode == 55 and .speed == 5 and .fec == 1' >/dev/null || fail 'Target state not confirmed; inspect status.'
echo 'CPSS reports target state. Verify link and connectivity separately.'
