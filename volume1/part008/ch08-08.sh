# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 8: Adding Monitoring of PostgreSQL (LXC 109)
# Section: 8.4 Adding and Applying the Job
# Run on: LXC 103 lxc-prometheus (root)
# Script 8 of chapter 8 in this part

systemctl reload prometheus

echo "=== SERVICE STATUS ==="
systemctl show prometheus -p ActiveState -p SubState -p MainPID

echo
echo "=== RELOAD LOG ==="
journalctl -u prometheus --since "2 minutes ago" --no-pager \
  | tail -30
