# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 93 — Chapter 3: Building the Backup
# Section: 3.3 Owners of the WAL and SHM Files
# Run on: VM 230
# Script 6 of chapter 3 in this part

echo "===== ACL TOOL ====="
command -v setfacl || true
command -v getfacl || true

echo
echo "===== BACKUP DIRECTORY ACL ====="
getfacl -p /var/backups/ai-defense-manager/daily 2>/dev/null || true

echo
echo "===== SERVICE USER ====="
id ai-defense

echo
echo "===== CURRENT DB FILE OWNERSHIP ====="
stat -c '%A %a %U:%G %n' /opt/ai-defense-manager/data/ai-defense.db*
