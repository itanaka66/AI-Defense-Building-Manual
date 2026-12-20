# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 10: Adding Monitoring of Grafana (LXC 105) Itself
# Section: 10.3 Adding and Applying the Job
# Run on: LXC 103 lxc-prometheus (root)
# Script 7 of chapter 10 in this part

echo "=== RELOAD PROMETHEUS CONFIGURATION ==="
systemctl reload prometheus

echo
echo "=== SERVICE STATUS ==="
systemctl show prometheus \
  -p ActiveState -p SubState -p MainPID

echo
echo "=== RECENT CONFIGURATION LOGS ==="
journalctl -u prometheus --since "2 minutes ago" --no-pager \
  | tail -30
