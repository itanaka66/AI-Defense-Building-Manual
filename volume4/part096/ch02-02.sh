# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 2: Building the Shadow Environment
# Section: 2.2 Copying the Source and Switching the DB Path
# Run on: VM 230
# Script 2 of chapter 2 in this part

set -e

SRC=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

cp -a "$SRC/app/." "$SHADOW/app/"
cp -a "$SRC/requirements.lock" "$SHADOW/"

echo "===== COPIED SOURCE ====="
find "$SHADOW/app" -type f | wc -l
du -sh "$SHADOW/app"
stat -c '%A %U:%G %n' "$SHADOW/app" "$SHADOW/requirements.lock"

echo
echo "===== SERVICE USER READ ACCESS ====="
runuser -u ai-defense -- test -r "$SHADOW/requirements.lock"
runuser -u ai-defense -- test -r "$SHADOW/app/agents/security_report.py"
echo "SOURCE_READABLE: yes"

echo
echo "===== SHADOW DATABASE PATH IN SOURCE ====="
grep -R -n --include='*.py' \
  'DB_PATH[[:space:]]*=' "$SHADOW/app"
