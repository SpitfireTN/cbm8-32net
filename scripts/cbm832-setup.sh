#!/bin/bash
CBM8-32NET_CFG="${CBM8-32NET_CFG:-$(cd "$(dirname "$0")/.." && pwd)/config.sh}"; . "$CBM8-32NET_CFG"
# Install the CBM8-32NET hourly sync on ${C128_HOST}. Run ON ${C128_HOST}.
set -e
RN=${CBM8-32NET_DIR}
# 1. deploy cmdhd_seq.py to ${DS2_HOST} (DS2 NET.ONELINERS extraction)
ssh -o ConnectTimeout=15 ${DS2_HOST} 'mkdir -p ${DS2_CBM8-32NET_DIR}'
scp -q "$RN/cmdhd_seq.py" ${DS2_HOST}:${DS2_CBM8-32NET_DIR}/
ssh -o ConnectTimeout=15 ${DS2_HOST} "python3 -c \"import sys;sys.path.insert(0,'${DS2_CBM8-32NET_DIR}');import cmdhd_seq;print('${DS2_HOST} extract OK:',len(cmdhd_seq.read_enet_oneliners('${DS2_IMAGE}')),'bytes')\""
# 2. install systemd user units
mkdir -p ~/.config/systemd/user
cp "$RN/cbm832-sync.service" "$RN/cbm832-sync.timer" ~/.config/systemd/user/
chmod +x "$RN/cbm832-hourly.sh"
systemctl --user daemon-reload
systemctl --user enable --now cbm832-sync.timer
echo "=== timer installed ==="
systemctl --user list-timers cbm832-sync.timer --no-pager || true
echo "=== first manual run (should be no-op: wall already current) ==="
"$RN/cbm832-hourly.sh" || true
tail -n 3 "$RN/cbm832.log" 2>/dev/null || echo "(no log yet)"
echo "CBM8-32NET hourly sync installed."
