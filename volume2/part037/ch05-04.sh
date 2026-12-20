# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 5: Restoring to LXC 110 and Testing
# Section: 5.3 Checking the Network Settings
# Run on: pve
# Script 4 of chapter 5 in this part

echo "===== RESTORED CT STATUS ====="
pct status 110

echo "===== RESTORED CT CONFIG ====="
pct config 110

echo "===== PRODUCTION CT STATUS ====="
pct status 109
