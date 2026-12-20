# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 151 — Chapter 4: Denying Forwarding (FORWARD) Too
# Section: 4.2 Setting FORWARD to drop
# Run on: PVE host
# Script 7 of chapter 4 in this part

for p in 25 587 993 4190; do timeout 3 bash -c "</dev/tcp/192.168.0.250/$p" 2>/dev/null && echo "PASS: TCP $p OPEN" || echo "FAIL: TCP $p BLOCKED"; done
