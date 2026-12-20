# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 40 — Chapter 3: The First Backup
# Section: 3.3 Checking the Generation Directories
# Run on: pve
# Script 3 of chapter 3 in this part

BASE="/mnt/pve/backup/postgresql"

echo "===== DAILY GENERATIONS ====="
find "$BASE/daily" -mindepth 1 -maxdepth 1 -printf '%f  %y\n' | sort

echo
echo "===== WEEKLY GENERATIONS ====="
find "$BASE/weekly" -mindepth 1 -maxdepth 1 -printf '%f  %y\n' | sort

echo
echo "===== MONTHLY GENERATIONS ====="
find "$BASE/monthly" -mindepth 1 -maxdepth 1 -printf '%f  %y\n' | sort

echo
echo "===== STAGING CONTENTS ====="
find "$BASE/.staging" -mindepth 1 -maxdepth 2 -printf '%y %p\n' 2>/dev/null

echo
echo "===== BACKUP ROOT FILESYSTEM ====="
findmnt -T "$BASE" -o TARGET,SOURCE,FSTYPE,OPTIONS
