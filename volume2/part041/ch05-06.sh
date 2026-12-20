# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 5: Checking the Restored PostgreSQL
# Section: 5.5 Stopping CTID 310
# Run on: pve
# Script 6 of chapter 5 in this part

echo "===== SHUTDOWN RESTORE TEST CONTAINER ====="
pct shutdown 310 --timeout 60
SHUTDOWN_EXIT=$?
echo "SHUTDOWN_EXIT=$SHUTDOWN_EXIT"

echo
echo "===== VERIFY CONTAINER STATUS ====="
pct status 310

echo
echo "===== VERIFY ISOLATION AND AUTOSTART ====="
pct config 310 | grep -E '^(hostname|onboot|net0|rootfs):'

echo
echo "===== VERIFY PRODUCTION CONTAINER 109 ====="
pct status 109
