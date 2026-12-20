# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 2: Why the Collector Could Not Read After the Switch
# Section: 2.3 The Process That Creates the Files
# Run on: VM 220
# Script 5 of chapter 2 in this part

for p in 1701 1873; do echo "===== PID $p ====="; ls -l /proc/$p/fd 2>/dev/null | grep -E 'alerts(\.json|/)|ossec-alerts'; done
