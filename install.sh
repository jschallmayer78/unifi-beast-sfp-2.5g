#!/bin/sh
set -eu
[ "$(id -u)" = 0 ] || { echo 'Run as root.' >&2; exit 1; }
[ "$#" -eq 0 ] || { echo 'Usage: ./install.sh' >&2; exit 1; }
SRC=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
DEST=/data/unifi-beast-sfp-2.5g
[ -d /data ] || { echo '/data is missing.' >&2; exit 1; }
[ ! -e "$DEST" ] || { echo 'Installation already exists; preserve its adapters and snapshots. Remove it manually after backup to reinstall.' >&2; exit 1; }
mkdir -m 700 "$DEST"
for f in lib.sh force-sfp-2.5g.sh status.sh rollback.sh read-port.sh verify-response.sh; do install -m 700 "$SRC/$f" "$DEST/$f"; done
install -m 600 "$SRC/parse-port.jq" "$DEST/parse-port.jq"
install -m 600 "$SRC/parse-status.jq" "$DEST/parse-status.jq"
install -m 600 "$SRC/config.conf" "$DEST/config.conf"
install -m 644 "$SRC/systemd/beast-sfp-2.5g.service" /etc/systemd/system/beast-sfp-2.5g.service
systemctl daemon-reload
echo 'Installed only. No start, enable, or device operation was performed.'
echo 'Read README.md before any explicit start or boot activation.'
