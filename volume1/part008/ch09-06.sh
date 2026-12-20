# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 9: Adding Monitoring of Prometheus (LXC 103) Itself
# Section: 9.2 Adding and Applying the Job
# Run on: LXC 103 lxc-prometheus (root)
# Script 6 of chapter 9 in this part

systemctl reload prometheus

echo "=== SERVICE STATUS ==="
systemctl show prometheus -p ActiveState -p SubState -p MainPID

echo
echo "=== RELOAD LOG ==="
journalctl -u prometheus --since "2 minutes ago" --no-pager \
  | tail -20
