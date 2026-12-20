# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 5: Deciding the Schedule
# Section: 5.3 Checking the Time
# Run on: pve
# Script 4 of chapter 5 in this part

echo "===== HOST TIMEZONE ====="
timedatectl show -p Timezone -p LocalRTC -p NTPSynchronized

echo
echo "===== DAILY 03:00 SCHEDULE VALIDATION ====="
systemd-analyze calendar '*-*-* 03:00:00'
