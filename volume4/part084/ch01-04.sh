# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 1: Checking the DB Migration and Backups
# Section: 1.4 The FSS Verification Service Is Failing
# Run on: VM 230
# Script 4 of chapter 1 in this part

echo "===== 1. FSS VERIFY SERVICE DEFINITION ====="
systemctl cat ai-defense-fss-verify.service

echo
echo "===== 2. FSS VERIFY TIMER DEFINITION ====="
systemctl cat ai-defense-fss-verify.timer

echo
echo "===== 3. FSS SERVICE STATUS ====="
systemctl show ai-defense-fss-verify.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo
echo "===== 4. DATA AND BACKUP-RELATED MOUNTS ====="
findmnt -T /opt/ai-defense-manager/data
df -hT /opt/ai-defense-manager/data

echo
echo "===== 5. BACKUP DIRECTORY CANDIDATES ====="
find /var/backups /srv /mnt /opt \
  -maxdepth 3 -type d \
  \( -iname '*backup*' -o -iname '*snapshot*' \) \
  -print 2>/dev/null | sort

echo
echo "===== 6. DATABASE SIDE FILE METADATA ====="
find /opt/ai-defense-manager/data -maxdepth 1 -type f \
  \( -name 'ai-defense.db*' \) \
  -exec stat -c '%A %U:%G %s bytes %n' {} \;

echo
echo "===== 7. READ-ONLY BACKUP AUDIT COMPLETE ====="
