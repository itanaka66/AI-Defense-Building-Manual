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
