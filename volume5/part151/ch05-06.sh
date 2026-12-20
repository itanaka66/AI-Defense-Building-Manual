# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 5: Confirming That the Rules Survive a Reboot
# Section: 5.2 Rebooting LXC401
# Run on: PVE host
# Script 6 of chapter 5 in this part

for p in 25 465 587 993 4190; do timeout 3 bash -c "</dev/tcp/192.168.0.250/$p" 2>/dev/null && echo "PASS: TCP $p OPEN" || echo "FAIL: TCP $p BLOCKED"; done
