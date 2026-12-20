# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 11: Validating the Read Position at Startup
# Section: 11.1 Creating a Test Copy
# Run on: security-core VM 220 (root)
# Script 1 of chapter 11 in this part

TEST_FILE=/tmp/wazuh-collector-step330-test.py

cp --preserve=mode,ownership \
  /usr/local/lib/wazuh-collector/collector.py \
  "$TEST_FILE"

chmod 600 "$TEST_FILE"

echo "=== TEST COPY ==="
stat -c '%n | owner=%U:%G | mode=%a | size=%s' "$TEST_FILE"

echo
echo "=== HASH COMPARISON ==="
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py \
  "$TEST_FILE"

echo
echo "=== PYTHON SYNTAX CHECK ==="
python3 -m py_compile "$TEST_FILE" \
  && echo "PASS: syntax valid"
