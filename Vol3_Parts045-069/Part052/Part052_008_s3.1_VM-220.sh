echo "===== VM220: RELAY MINIMAL FIX PRECHECK ====="

cd /opt/ai-defense-relay

echo
echo "--- Existing import block ---"
sed -n '1,25p' relay.py

echo
echo "--- Backup directory availability ---"
install -d -m 700 /var/backups/ai-defense-relay
stat -c 'owner=%U:%G mode=%a path=%n' \
  /var/backups/ai-defense-relay

echo
echo "--- Current source hash ---"
sha256sum relay.py

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
