# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 6: Deleting the Test LXC
# Section: 6.2 Deleting It
# Run on: pve
# Script 4 of chapter 6 in this part

echo "===== TEST CT 110 ====="
pct status 110

echo "===== PRODUCTION CT 109 ====="
pct status 109

echo "===== BACKUP FILES ====="
pvesm list local --content backup
