# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 39 — Chapter 6: Registering the LXC 109 Job While Disabled
# Run on: pve
# Script 2 of chapter 6 in this part

echo "===== REGISTERED BACKUP JOB ====="
pvesh get /cluster/backup --output-format json-pretty

echo
echo "===== BACKUP JOB CONFIGURATION ====="
cat /etc/pve/jobs.cfg
