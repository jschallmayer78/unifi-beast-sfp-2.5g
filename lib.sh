#!/bin/sh
# Internal helpers. All paths and mutation targets are fixed intentionally.
set -eu
PATH=/usr/sbin:/usr/bin:/sbin:/bin
export PATH
BASE=/data/unifi-beast-sfp-2.5g
STATE=$BASE/state
fail() { echo "ERROR: $*" >&2; exit 1; }
root() { [ "$(id -u)" = 0 ] || fail 'Run as root.'; }
require_tools() { for t in jq timeout cpss-app-client flock; do command -v "$t" >/dev/null 2>&1 || fail "Missing $t"; done; }
platform() {
    root; require_tools
    [ "$(uname -r)" = 6.6.46-ui-cn10k ] || fail 'Unsupported kernel; refusing operation.'
    [ -r /proc/device-tree/model ] || fail 'Cannot verify hardware model.'
    [ "$(tr -d '\000' </proc/device-tree/model)" = 'UDM-Beast' ] || fail 'Device-tree model is not UDM-Beast.'
    [ -d /sys/class/net/eth10 ] || fail 'eth10 missing.'
    mapping=/etc/lagd/configs/udm-beast-ea4c.json
    [ -r "$mapping" ] || fail 'Beast mapping file missing.'
    jq -e '(."board-id" == "ea4c") and (."cpu-port" == 10) and
      (([.interfaces[] | select(.id == "eth10")]) as $p |
       ($p | length) == 1 and $p[0].impl == "cpss" and
       $p[0]."phy-port-id" == 8 and $p[0].vlan == 4086)' "$mapping" >/dev/null || fail 'Unexpected Beast port mapping.'
}
# Platform validates the board mapping; CPSS status reports port 8 only.
read_port() {
    output=$(timeout 12 "$BASE/read-port.sh") || fail 'Read-only port query failed.'
    printf '%s\n' "$output" | jq -e '
      type == "object" and .port == 8 and
      ((.mode == 6 and .speed == 2 and .fec == 1) or
       (.mode == 55 and .speed == 5 and .fec == 1))' >/dev/null || fail 'Unverified mapping or unsupported port state.'
    printf '%s\n' "$output" | jq -c '{port,mode,speed,fec}'
}
preflight_response() {
    "$BASE/verify-response.sh" --ready </dev/null >/dev/null 2>&1 || fail 'Response verifier not ready; no changes made.'
}
send_state() {
    mode=$1; speed=$2; fec=$3
    case "$mode/$speed/$fec" in 6/2/1|55/5/1) ;; *) fail 'Unsupported target.' ;; esac
    request=$(jq -cn --argjson m "$mode" --argjson s "$speed" --argjson f "$fec" '{path:"ports/reconfigure/8",params:{mode:$m,speed:$s,fec:$f}}')
    response=$(timeout 15 cpss-app-client --request "$request") || fail 'CPSS command failed or timed out; state is unknown. Inspect status; no automatic retry.'
    json=$(printf '%s\n' "$response" | sed -n '/^[[:space:]]*{/,$p' | jq -e -s 'if length == 1 then .[0] else error("expected one response") end') || fail 'Malformed CPSS reply; state unknown.'
    printf '%s\n' "$json" | "$BASE/verify-response.sh" || fail 'CPSS response not verified; state is unknown. Inspect status.'
}
lock() { mkdir -p "$STATE"; chmod 700 "$STATE"; exec 9>"$STATE/lock"; flock -n 9 || fail 'Another operation is in progress.'; }
snapshot() {
    # Retain every original JSON snapshot, including already-tweaked states.
    old_umask=$(umask); umask 077
    f=$(mktemp "$STATE/before.XXXXXXXX.json") || fail 'Cannot create snapshot.'
    printf '%s\n' "$1" >"$f" || fail 'Cannot write snapshot.'
    umask "$old_umask"
    printf '%s\n' "$f"
}
