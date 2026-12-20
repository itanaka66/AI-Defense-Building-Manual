# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.6 Enabling log_connections
# Run on: the Proxmox host (root@pve)
# Script 12 of chapter 8 in this part

pct exec 109 -- bash -c '
CONF=/etc/postgresql/17/main/postgresql.conf
AUTO=/var/lib/postgresql/17/main/postgresql.auto.conf

echo "===== MAIN CONFIG ====="
grep -nEi "^[[:space:]]*(include|include_dir|include_if_exists|log_connections|log_disconnections)" "$CONF" || true

echo
echo "===== AUTO CONFIG ====="
if [ -f "$AUTO" ]; then
    grep -nEi "^[[:space:]]*(log_connections|log_disconnections)" "$AUTO" || true
else
    echo "postgresql.auto.conf not found"
fi

echo
echo "===== CONFIG DIRECTORY ====="
ls -la /etc/postgresql/17/main/conf.d 2>/dev/null || true
'
