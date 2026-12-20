# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 5: Deciding the Schedule
# Section: 5.2 Proxmox's Version and Backup Job Features
# Run on: pve
# Script 3 of chapter 5 in this part

echo "===== VZDUMP MANUAL ====="
if man -w vzdump >/dev/null 2>&1; then
  man -P cat vzdump | col -b | grep -n -A8 -B3 -E 'snapshot|prune-backups|keep-daily|keep-weekly|keep-monthly|storage|mode'
else
  echo "vzdump manual not found"
fi

echo
echo "===== BACKUP JOB API PARAMETERS ====="
pvesh usage /cluster/backup --verbose 2>&1

echo
echo "===== BACKUP JOB API SCHEMA ====="
pvesh get /cluster/backup --output-format json-pretty
