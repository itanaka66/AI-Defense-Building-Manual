# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 2: Making the 422 Response a Fixed Message
# Section: 2.3 Checking Before the Change
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: VALIDATION SANITIZER PRE-PATCH AUDIT ====="

echo
echo "--- Current source metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' app/main.py

echo
echo "--- Current source SHA256 ---"
sha256sum app/main.py

echo
echo "--- Existing approved backup ---"
if [ -f /var/backups/ai-defense-manager/api-auth-20261124/app-main.py ]; then
  stat -c 'BACKUP_OWNER=%U:%G MODE=%a SIZE=%s' \
    /var/backups/ai-defense-manager/api-auth-20261124/app-main.py
  sha256sum /var/backups/ai-defense-manager/api-auth-20261124/app-main.py
else
  echo "EXISTING_BACKUP_NOT_FOUND"
fi

echo
echo "--- Existing imports and app construction ---"
sed -n '1,12p' app/main.py
sed -n '82,125p' app/main.py

echo
echo "SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
