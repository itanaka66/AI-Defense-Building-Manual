# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 43 — Chapter 3: Mounting After Waiting for TrueNAS
# Section: 3.2 Saving the Original Settings and Testing the Script
# Run on: pve
# Script 2 of chapter 3 in this part

BACKUP_DIR="/root/nfs-config-backup-20261123-091709"

echo "===== CREATE VERIFIED BACKUP OF ORIGINAL MOUNT UNIT ====="
install -D -m 0644 \
  /etc/systemd/system/mnt-pve-backup.mount \
  "$BACKUP_DIR/original-mnt-pve-backup.mount"

cmp -s \
  /etc/systemd/system/mnt-pve-backup.mount \
  "$BACKUP_DIR/original-mnt-pve-backup.mount"
echo "ORIGINAL_CONFIG_BACKUP_MATCH=$?"

echo
echo "===== VERIFY ORIGINAL MOUNT CONFIGURATION ====="
cat "$BACKUP_DIR/original-mnt-pve-backup.mount"

echo
echo "===== VERIFY READINESS SCRIPT CONTENT ====="
sed -n '1,200p' /usr/local/sbin/truenas-nfs-ready.sh

echo
echo "===== VERIFY SYSTEMD CONFIGURATION SYNTAX ====="
systemd-analyze verify \
  /etc/systemd/system/truenas-nfs-ready.service \
  /etc/systemd/system/mnt-pve-backup.mount
echo "SYSTEMD_VERIFY_EXIT=$?"

echo
echo "===== RUN READINESS CHECK ONLY (NO MOUNT) ====="
 /usr/local/sbin/truenas-nfs-ready.sh
echo "READINESS_CHECK_EXIT=$?"

echo
echo "===== VERIFY BACKUP FILE ====="
ls -l "$BACKUP_DIR/original-mnt-pve-backup.mount"
sha256sum \
  "$BACKUP_DIR/original-mnt-pve-backup.mount" \
  /etc/systemd/system/mnt-pve-backup.mount
