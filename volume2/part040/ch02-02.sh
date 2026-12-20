# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 40 — Chapter 2: Checking the Script and Registering the Units
# Section: 2.2 Checking How 02:00 Is Written
# Run on: pve
# Script 2 of chapter 2 in this part

echo "===== BACKUP TARGET AND DATABASE DUMP ====="
grep -n -E '^(CTID|MOUNT|BASE|DAILY|WEEKLY|MONTHLY|STAGING|LOCK)=|pct exec|pg_dump|pg_dumpall|database-list|extensions.tsv|SHA256SUMS' \
  /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== PUBLISH AND RETENTION LOGIC ====="
grep -n -A35 -B5 -E 'Publish daily|prune_generations|rm -rf' \
  /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== SYSTEMD SCHEDULE VALIDATION ====="
systemd-analyze calendar '*-*-* 02:00:00'
