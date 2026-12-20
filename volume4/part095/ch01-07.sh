# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 1: Examining the Running API
# Section: 1.2 Start Time and Update Times
# Run on: VM 230
# Script 7 of chapter 1 in this part

echo "===== SYSTEMD RESTART POLICY ====="
systemctl show ai-defense-manager.service \
  -p Restart -p RestartSec -p KillSignal \
  -p TimeoutStopUSec -p TimeoutStartUSec

echo
echo "===== SERVICE UNIT ====="
systemctl cat ai-defense-manager.service \
  | sed -E 's/(TOKEN|PASSWORD|SECRET|KEY)=.*/\1=[REDACTED]/I'

echo
echo "===== UVICORN PROCESS TREE ====="
ps -eo pid,ppid,lstart,args \
  | grep -E '[u]vicorn|[g]unicorn|[p]ython.*app.main'
