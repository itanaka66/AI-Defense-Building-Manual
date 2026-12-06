echo "===== BACKUP TARGET AND DUMP COMMANDS ====="
grep -n -E '^(CTID|MOUNT|BASE|DAILY|WEEKLY|MONTHLY|STAGING|LOCK)=|pct exec|pg_dump|pg_dumpall|database-list|extensions.tsv|SHA256SUMS' \
  /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== PUBLISH AND DELETE OPERATIONS ====="
grep -n -A35 -B5 -E 'Publish daily|prune_generations|rm -rf' \
  /usr/local/sbin/pg-logical-backup.sh
