#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
for f in "$ROOT"/*.sh "$ROOT"/tests/*.sh; do sh -n "$f"; done
command -v jq >/dev/null
success='{"port":8,"cpssDxChPortManagerEventSet/delete":"GT_OK (0)","cpssDxChPortManagerPortParamsSet":"GT_OK (0)","cpssDxChPortManagerEventSet/create":"GT_OK (0)"}'
printf '%s\n' "$success" | "$ROOT/verify-response.sh"
for bad in '{"port":8}' '{"status":"GT_OK"}' '{"port":8,"cpssDxChPortManagerEventSet/delete":"GT_OK (0)","cpssDxChPortManagerPortParamsSet":"GT_OK (0)","cpssDxChPortManagerEventSet/create":"GT_FAIL (1)"}'; do
  if printf '%s\n' "$bad" | "$ROOT/verify-response.sh"; then echo 'FAIL: bad response accepted' >&2; exit 1; fi
done
one='{"port":8,"cpssDxChPortManagerPortParamsGet":"GT_OK (0)","cpssDxChPortManagerStatusGet":"GT_OK (0)","regPort":{"ifMode":"CPSS_PORT_INTERFACE_MODE_1000BASE_X_E (6)","speed":"CPSS_PORT_SPEED_1000_E (2)","fecType":"CPSS_PORT_FEC_MODE_DISABLED_E (1)"}}'
printf '%s\n' "$one" | jq -e -f "$ROOT/parse-port.jq" | jq -e '.mode == 6 and .speed == 2 and .fec == 1' >/dev/null
two=$(printf '%s\n' "$one" | sed 's/1000BASE_X_E (6)/2500BASE_X_E (55)/;s/SPEED_1000_E (2)/SPEED_2500_E (5)/')
printf '%s\n' "$two" | jq -e -f "$ROOT/parse-port.jq" | jq -e '.mode == 55 and .speed == 5 and .fec == 1' >/dev/null
if printf '%s\n' "$one" | sed 's/"port":8/"port":9/' | jq -e -f "$ROOT/parse-port.jq" >/dev/null 2>&1; then echo 'FAIL: wrong port accepted' >&2; exit 1; fi
echo 'PASS: syntax and offline parser checks (no device operations)'
