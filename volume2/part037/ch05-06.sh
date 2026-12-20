# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 5: Restoring to LXC 110 and Testing
# Section: 5.3 Checking the Network Settings
# Run on: pve
# Script 6 of chapter 5 in this part

echo "===== TEST CT 110 CONFIG ====="
pct config 110 | grep -E '^(hostname|net0|onboot|rootfs|memory|cores):'

echo "===== TEST CT 110 STATUS ====="
pct status 110

echo "===== PRODUCTION CT 109 STATUS ====="
pct status 109
