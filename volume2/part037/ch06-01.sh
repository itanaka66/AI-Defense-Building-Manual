# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 6: Deleting the Test LXC
# Section: 6.1 Stopping It
# Run on: pve
# Script 1 of chapter 6 in this part

pct shutdown 110 --timeout 60
echo "===== TEST CT STATUS ====="
pct status 110
echo "===== PRODUCTION CT STATUS ====="
pct status 109
