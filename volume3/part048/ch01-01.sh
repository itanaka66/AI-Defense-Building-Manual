# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 1: Saving the Files Before the Change
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== AI DEFENSE MANAGER PRE-CHANGE BACKUP ====="

BACKUP_ROOT="/var/backups/ai-defense-manager"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$STAMP"

echo "--- Create protected backup directory ---"
install -d -m 700 "$BACKUP_ROOT"
install -d -m 700 "$BACKUP_DIR"

echo "BACKUP_DIR=$BACKUP_DIR"

FILES=(
  "app/services/wazuh_relay.py"
  "app/services/event_sanitizer.py"
  "app/services/ai_analysis.py"
  "app/schemas/security_event.py"
  "app/api/wazuh.py"
)

BACKUP_OK=1

for REL in "${FILES[@]}"; do
  SRC="/opt/ai-defense-manager/$REL"
  DST="$BACKUP_DIR/$REL"

  echo
  echo "--- BACKUP: $REL ---"

  if [ ! -f "$SRC" ]; then
    echo "ERROR=SOURCE_NOT_FOUND"
    BACKUP_OK=0
    continue
  fi

  install -d -m 700 "$(dirname "$DST")"

  if cp -a "$SRC" "$DST"; then
    echo "COPY=OK"
  else
    echo "COPY=FAILED"
    BACKUP_OK=0
    continue
  fi

  SRC_HASH="$(sha256sum "$SRC" | awk '{print $1}')"
  DST_HASH="$(sha256sum "$DST" | awk '{print $1}')"

  echo "SOURCE_SHA256=$SRC_HASH"
  echo "BACKUP_SHA256=$DST_HASH"

  if [ "$SRC_HASH" = "$DST_HASH" ] && cmp -s "$SRC" "$DST"; then
    echo "VERIFY=PASS"
  else
    echo "VERIFY=FAILED"
    BACKUP_OK=0
  fi

  stat -c 'BACKUP_OWNER=%U:%G MODE=%a SIZE=%s' "$DST"
done

echo
echo "===== BACKUP RESULT ====="

if [ "$BACKUP_OK" -eq 1 ]; then
  echo "BACKUP_STATUS=SUCCESS"
else
  echo "BACKUP_STATUS=FAILED"
fi

echo "BACKUP_DIR=$BACKUP_DIR"
echo "PRODUCTION_SERVICE_MODIFIED=NO"
echo "APPLICATION_FILES_MODIFIED=NO"
echo "DATABASE_ACCESSED=NO"
