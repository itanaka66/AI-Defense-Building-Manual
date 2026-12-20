# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 49 — Chapter 2: Fixing the Relay
# Section: 2.1 Saving a Copy
# Run on: VM 220
# Script 1 of chapter 2 in this part

echo "===== AI DEFENSE RELAY PRE-CHANGE BACKUP ====="

SOURCE="/opt/ai-defense-relay/relay.py"
BACKUP_DIR="/var/backups/ai-defense-relay"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$BACKUP_DIR/$STAMP"

echo
echo "--- Source metadata ---"
stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s' "$SOURCE"

echo
echo "--- Create backup ---"
mkdir -p "$BACKUP"
cp -a "$SOURCE" "$BACKUP/relay.py"

echo
echo "--- SHA256 verification ---"
SOURCE_HASH="$(sha256sum "$SOURCE" | awk '{print $1}')"
BACKUP_HASH="$(sha256sum "$BACKUP/relay.py" | awk '{print $1}')"

echo "SOURCE_SHA256=$SOURCE_HASH"
echo "BACKUP_SHA256=$BACKUP_HASH"

if [ "$SOURCE_HASH" = "$BACKUP_HASH" ]; then
  echo "BACKUP_INTEGRITY=PASS"
else
  echo "BACKUP_INTEGRITY=FAIL"
fi

echo
echo "--- Backup metadata ---"
stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s' "$BACKUP/relay.py"

echo
echo "BACKUP_PATH=$BACKUP"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "SOURCE_MODIFIED=NO"
