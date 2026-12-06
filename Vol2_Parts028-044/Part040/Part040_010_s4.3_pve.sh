SCRIPT="/usr/local/sbin/pg-logical-backup.sh"

echo "===== INSTALLED SCRIPT: FULL CONTENT ====="
nl -ba "$SCRIPT"

echo
echo "===== SCRIPT CHECKSUM ====="
sha256sum "$SCRIPT"

echo
echo "===== ORIGINAL SCRIPT BACKUP CHECKSUM ====="
sha256sum /root/pg-logical-backup.sh.before-safety-fix-20261122

echo
echo "===== IMPORTANT FUNCTION MARKERS ====="
grep -nE '^(verify_backup_dir|cleanup|create_generation|prune_generations)\(\)|Daily backup|Weekly generation|Monthly generation|completed successfully|rm -rf|cp -al|mv -T' "$SCRIPT"

echo
echo "===== TIMER STATE ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
