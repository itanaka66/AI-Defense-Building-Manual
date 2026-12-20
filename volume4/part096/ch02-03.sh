# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 2: Building the Shadow Environment
# Section: 2.2 Copying the Source and Switching the DB Path
# Run on: VM 230
# Script 3 of chapter 2 in this part

set -e

FILE=/var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
OLD='DB_PATH = Path("/opt/ai-defense-manager/data/ai-defense.db")'
NEW='DB_PATH = Path("/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db")'

grep -Fqx "$OLD" "$FILE" || {
  echo "ABORT: expected original DB_PATH not found"
  exit 1
}

sed -i "s|$OLD|$NEW|" "$FILE"

echo "===== SHADOW DB PATH ====="
grep -n '^DB_PATH' "$FILE"

echo
echo "===== PRODUCTION SOURCE UNCHANGED ====="
grep -n '^DB_PATH' \
  /opt/ai-defense-manager/app/services/analysis_history.py
