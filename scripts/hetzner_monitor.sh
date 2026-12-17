#!/bin/bash
# Hetzner Cloud monitor: server status, extra paid resources, disk, RAM.
# Requires hcloud CLI + token in /root/.openclaw-neuro/.hetzner_token
set -uo pipefail

TOKEN_FILE="/root/.openclaw-neuro/.hetzner_token"
SERVER_NAME="${1:-ubuntu-2gb-fsn1-1}"

if [ ! -f "$TOKEN_FILE" ]; then
  echo "ERROR: token file not found: $TOKEN_FILE"
  exit 1
fi
export HCLOUD_TOKEN
HCLOUD_TOKEN="$(cat "$TOKEN_FILE")"

echo "=== SERVER ($SERVER_NAME) ==="
hcloud server describe "$SERVER_NAME" -o json 2>&1 | python3 -c "
import json,sys
try:
    d=json.load(sys.stdin)
    print('status:', d.get('status'))
    print('server_type:', d.get('server_type',{}).get('name'))
except Exception as e:
    print('ERROR parsing server json:', e)
"

echo ""
echo "=== VOLUMES ==="
hcloud volume list 2>&1
echo "volumes_count=$(hcloud volume list -o noheader 2>/dev/null | wc -l)"

echo ""
echo "=== IMAGES (snapshot type - billable user snapshots) ==="
hcloud image list -t snapshot 2>&1
echo "snapshots_count=$(hcloud image list -t snapshot -o noheader 2>/dev/null | wc -l)"

echo ""
echo "=== IMAGES (backup type - automatic backups) ==="
hcloud image list -t backup 2>&1
echo "backups_count=$(hcloud image list -t backup -o noheader 2>/dev/null | wc -l)"

echo ""
echo "=== IMAGES (system/app - free base images, NOT billed, for reference only) ==="
echo "system_count=$(hcloud image list -t system -o noheader 2>/dev/null | wc -l)"
echo "app_count=$(hcloud image list -t app -o noheader 2>/dev/null | wc -l)"

echo ""
echo "=== FLOATING IPS ==="
hcloud floating-ip list 2>&1
echo "floating_ips_count=$(hcloud floating-ip list -o noheader 2>/dev/null | wc -l)"

echo ""
echo "=== LOAD BALANCERS ==="
hcloud load-balancer list 2>&1
echo "load_balancers_count=$(hcloud load-balancer list -o noheader 2>/dev/null | wc -l)"

echo ""
echo "=== DISK (local, this host) ==="
df -h /

echo ""
echo "=== RAM (local, this host) ==="
free -h
