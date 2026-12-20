# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 6: Alert Rules for the Wazuh Platform
# Section: 6.3 Checking and Loading
# Run on: pve
# Script 4 of chapter 6 in this part

pct exec 103 -- bash -lc '
echo "===== PROMETHEUS RELOAD ====="
systemctl reload prometheus
echo "RELOAD_EXIT=$?"

echo
echo "===== SERVICE STATUS ====="
systemctl is-active prometheus

echo
echo "===== MAIN PID ====="
systemctl show prometheus -p MainPID

echo
echo "===== RECENT LOG ====="
journalctl -u prometheus -n 15 --no-pager
'
