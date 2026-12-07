#!/bin/sh
set -eu
[ "$(id -u)" = 0 ] || { echo 'Run as root.' >&2; exit 1; }
[ "$#" -eq 0 ] || { echo 'Usage: ./uninstall.sh' >&2; exit 1; }
systemctl disable beast-sfp-2.5g.service 2>/dev/null || :
rm -f /etc/systemd/system/beast-sfp-2.5g.service
systemctl daemon-reload
echo 'Service removed and disabled. /data/unifi-beast-sfp-2.5g and snapshots retained.'
echo 'Port state was not changed. See README for rollback and optional data removal.'
