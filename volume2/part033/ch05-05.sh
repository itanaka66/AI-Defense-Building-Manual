# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 5: Alert Rules
# Section: 5.5 Reloading Without a Restart
# Run on: pve
# Script 5 of chapter 5 in this part

pct exec 103 -- bash -lc '
echo "===== RELOAD CAPABILITY ====="
systemctl show prometheus -p CanReload -p ExecReload -p ActiveState -p MainPID
echo "===== SERVICE UNIT ====="
systemctl cat prometheus
'
