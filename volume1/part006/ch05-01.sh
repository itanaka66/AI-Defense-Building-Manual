# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 5: Searching the Per-Day Directories Recursively
# Section: 5.1 Creating a Test Copy
# Run on: security-core VM 220 (root)
# Script 1 of chapter 5 in this part

set -e

PROD=/usr/local/lib/wazuh-collector/collector.py
TEST=/tmp/wazuh-collector-rotation-test.py

echo "=== VERIFY PRODUCTION HASH ==="
sha256sum "$PROD"

echo
echo "=== CREATE ISOLATED TEST COPY ==="
install -o root -g root -m 755 "$PROD" "$TEST"

cmp "$PROD" "$TEST"

echo
echo "=== VERIFY TEST COPY ==="
sha256sum "$PROD" "$TEST"
stat -c '%n | %U:%G | %a | %s bytes' "$TEST"

echo
echo "=== IMPORTS AND PATH CONSTANTS ==="
sed -n '1,100p' "$TEST"

echo
echo "=== INODE SEARCH FUNCTION ==="
sed -n '300,395p' "$TEST"
