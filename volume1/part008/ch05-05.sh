# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 5: Forwarding to VictoriaMetrics (Remote Write)
# Section: 5.3 Applying and Checking the Forwarding
# Run on: LXC 103 lxc-prometheus (root)
# Script 5 of chapter 5 in this part

systemctl reload prometheus

echo "=== SERVICE STATUS ==="
systemctl is-active prometheus

echo
echo "=== RECENT REMOTE WRITE LOGS ==="
journalctl -u prometheus --since "2 minutes ago" --no-pager \
  | grep -Ei 'remote|write|error|failed' \
  | tail -n 20
