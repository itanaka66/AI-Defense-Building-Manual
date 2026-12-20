# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 1: Deploying Read Position Validation to Production
# Section: 1.3 Deploying to Production
# Run on: security-core VM 220 (root)
# Script 3 of chapter 1 in this part

set -euo pipefail

PROD=/usr/local/lib/wazuh-collector/collector.py
CANDIDATE=/tmp/wazuh-collector-step330-test.py
BACKUP=/usr/local/lib/wazuh-collector/collector.py.backup-before-step330-offset-20261119
TEMP=/usr/local/lib/wazuh-collector/.collector.py.step330.tmp

echo "=== PRE-INSTALL VALIDATION ==="
test "$(sha256sum "$PROD" | awk '{print $1}')" = \
  "ac2974775d46b902ee69b3e7219bf9cb550c7d8a65c38cbdf8ac89ecc67a5e96"
test "$(sha256sum "$CANDIDATE" | awk '{print $1}')" = \
  "df4a9ff6c55767851bf9c9831c1d96862e876a4f030d52aa9e394224e51d0a3e"
test ! -e "$BACKUP"
test ! -e "$TEMP"

echo "PASS: source hashes and backup path"

echo
echo "=== CREATE ADDITIONAL BACKUP ==="
cp -a "$PROD" "$BACKUP"
test "$(sha256sum "$BACKUP" | awk '{print $1}')" = \
  "ac2974775d46b902ee69b3e7219bf9cb550c7d8a65c38cbdf8ac89ecc67a5e96"
echo "PASS: additional backup created"

echo
echo "=== INSTALL CANDIDATE ATOMICALLY ==="
install -o root -g root -m 755 "$CANDIDATE" "$TEMP"
python3 -c 'from pathlib import Path; p=Path("'"$TEMP"'"); compile(p.read_text(encoding="utf-8"), str(p), "exec")'
mv -f "$TEMP" "$PROD"

echo
echo "=== POST-INSTALL VALIDATION ==="
sha256sum "$PROD" "$BACKUP"
stat -c '%n | %U:%G | %a | %s bytes' "$PROD" "$BACKUP"
python3 -c 'from pathlib import Path; p=Path("'"$PROD"'"); compile(p.read_text(encoding="utf-8"), str(p), "exec"); print("PASS: production syntax")'

echo
echo "=== SERVICE STATUS (NOT RESTARTED) ==="
systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
