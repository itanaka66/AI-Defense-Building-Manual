# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.6 Enabling log_connections
# Run on: the Proxmox host (root@pve)
# Script 14 of chapter 8 in this part

pct exec 109 -- bash -c '
set -e

CONF=/etc/postgresql/17/main/conf.d/99-wazuh-connection-logging.conf

printf "%s\n" \
  "# Wazuh PostgreSQL connection source IP collection" \
  "log_connections = on" \
  > "$CONF"

chown postgres:postgres "$CONF"
chmod 640 "$CONF"

echo "===== CREATED CONFIG ====="
stat -c "%U:%G %a %s bytes %n" "$CONF"
cat "$CONF"
'
