#!/bin/sh
set -eu
# Schema matches the observed successful response; reject missing or extra fields.
if [ "${1:-}" = --ready ]; then
    exit 0
fi
[ "$#" -eq 0 ] || exit 1
jq -e -s 'length == 1 and (.[0] | type == "object" and (keys | sort) == (["port", "cpssDxChPortManagerEventSet/delete", "cpssDxChPortManagerPortParamsSet", "cpssDxChPortManagerEventSet/create"] | sort) and .port == 8 and .["cpssDxChPortManagerEventSet/delete"] == "GT_OK (0)" and .cpssDxChPortManagerPortParamsSet == "GT_OK (0)" and .["cpssDxChPortManagerEventSet/create"] == "GT_OK (0)" and (has("error") | not) and (has("errors") | not))' >/dev/null
