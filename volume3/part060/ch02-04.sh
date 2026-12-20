# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 2: Making the 422 Response a Fixed Message
# Section: 2.3 Checking Before the Change
# Run on: VM 230
# Script 4 of chapter 2 in this part

echo "===== VM230: EXISTING SOURCE BACKUP INSPECTION ====="

BACKUP_DIR="/var/backups/ai-defense-manager/api-auth-20261124"

echo
echo "--- Backup directory ---"
ls -lah "$BACKUP_DIR"

echo
echo "--- Archive contents matching app/main.py ---"
find "$BACKUP_DIR" -maxdepth 1 -type f -name '*.tar*' -print0 |
while IFS= read -r -d '' archive; do
  echo "ARCHIVE=$archive"
  tar -tf "$archive" | grep -E '(^|/)app/main\.py$' || true
done

echo
echo "--- Current source metadata ---"
stat -c '%U:%G %a %s %n' /opt/ai-defense-manager/app/main.py

echo
echo "SOURCE_MODIFIED=NO"
echo "BACKUP_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
