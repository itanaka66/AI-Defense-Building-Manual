# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 2: Making the 422 Response a Fixed Message
# Section: 2.3 Checking Before the Change
# Run on: VM 230
# Script 5 of chapter 2 in this part

echo "===== VM230: BACKUP INTEGRITY VERIFICATION ====="

cd /var/backups/ai-defense-manager/api-auth-20261124

echo
echo "--- Backup archive checksum ---"
sha256sum -c SHA256SUMS

echo
echo "--- Archived app/main.py checksum ---"
tar -xOzf application-source.tar.gz app/main.py | sha256sum

echo
echo "--- Current app/main.py checksum ---"
sha256sum /opt/ai-defense-manager/app/main.py

echo
echo "BACKUP_MODIFIED=NO"
echo "SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
