# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 54 — Chapter 1: Saving Copies Before the Change
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== VM230: PRE-CHANGE BACKUP AND INTEGRITY CHECK ====="

cd /opt/ai-defense-manager

BACKUP_DIR="/var/backups/ai-defense-manager/llm-output-policy-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

FILES=(
  app/services/event_sanitizer.py
  app/services/ai_analysis.py
  app/services/analysis_history.py
  app/schemas/analysis_proposal.py
)

echo
echo "--- Source metadata and hashes ---"
for file in "${FILES[@]}"; do
  if [ -f "$file" ]; then
    stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s' "$file"
    sha256sum "$file"
  else
    echo "MISSING=$file"
  fi
done

echo
echo "--- Creating metadata-preserving backups ---"
for file in "${FILES[@]}"; do
  if [ -f "$file" ]; then
    mkdir -p "$BACKUP_DIR/$(dirname "$file")"
    cp -a "$file" "$BACKUP_DIR/$file"
  fi
done

echo
echo "--- Backup integrity verification ---"
for file in "${FILES[@]}"; do
  if [ -f "$file" ] && [ -f "$BACKUP_DIR/$file" ]; then
    ORIGINAL_HASH="$(sha256sum "$file" | awk '{print $1}')"
    BACKUP_HASH="$(sha256sum "$BACKUP_DIR/$file" | awk '{print $1}')"
    if [ "$ORIGINAL_HASH" = "$BACKUP_HASH" ]; then
      echo "BACKUP=PASS FILE=$file"
    else
      echo "BACKUP=FAIL FILE=$file"
    fi
  else
    echo "BACKUP=FAIL FILE=$file"
  fi
done

echo
echo "--- Backup directory ---"
printf '%s\n' "$BACKUP_DIR"
stat -c 'OWNER=%U:%G MODE=%a' "$BACKUP_DIR"

echo
echo "--- Test tooling ---"
if [ -x venv/bin/pytest ]; then
  echo "PYTEST=AVAILABLE"
else
  echo "PYTEST=NOT_FOUND"
fi

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SERVICE_RESTARTED=NO"
