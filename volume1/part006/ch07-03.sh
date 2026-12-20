# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 7: Deploying the Recursive-Search Version to Production
# Section: 7.2 Replacing the Production Code
# Run on: security-core VM 220 (root)
# Script 3 of chapter 7 in this part

set -euo pipefail

PROD="/usr/local/lib/wazuh-collector/collector.py"
CANDIDATE="/tmp/wazuh-collector-rotation-test.py"
BACKUP="/usr/local/lib/wazuh-collector/collector.py.backup-before-recursive-rotation-20261119"
EXPECTED="ac2974775d46b902ee69b3e7219bf9cb550c7d8a65c38cbdf8ac89ecc67a5e96"

echo "=== PRECHECK ==="

test -f "$PROD"
test -f "$CANDIDATE"
test ! -e "$BACKUP"

ACTUAL=$(sha256sum "$CANDIDATE" | awk '{print $1}')
test "$ACTUAL" = "$EXPECTED"

systemctl is-active --quiet wazuh-collector

/usr/bin/python3 -m py_compile "$CANDIDATE"

echo "PASS: candidate hash and syntax verified"
echo "PASS: production service is active"

echo
echo "=== BACKUP CURRENT PRODUCTION ==="

cp -a "$PROD" "$BACKUP"

cmp -s "$PROD" "$BACKUP"
echo "PASS: production backup verified"

echo
echo "=== PREPARE ATOMIC REPLACEMENT ==="

TEMP="${PROD}.new.$$"

install -o root -g root -m 755 "$CANDIDATE" "$TEMP"

test "$(sha256sum "$TEMP" | awk '{print $1}')" = "$EXPECTED"

echo
echo "=== ATOMIC REPLACEMENT ==="

mv -f "$TEMP" "$PROD"

echo
echo "=== VERIFY DEPLOYMENT ==="

sha256sum "$PROD" "$BACKUP"

stat -c '%n | %U:%G | %a | %s bytes' "$PROD" "$BACKUP"

test "$(sha256sum "$PROD" | awk '{print $1}')" = "$EXPECTED"
test "$(sha256sum "$BACKUP" | awk '{print $1}')" = \
  "7a81605628ccefa5284d6a32559d8431108e61fe3213fb74ae0479ec051d4244"

echo "PASS: atomic deployment completed"

echo
echo "=== SERVICE STILL RUNNING ==="

systemctl show wazuh-collector \
  -p ActiveState -p SubState -p MainPID -p NRestarts
