# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 2: The Test Copy and Stronger Input Validation
# Section: 2.1 Creating the Test Copy
# Run on: security-core VM 220 (root)
# Script 1 of chapter 2 in this part

TEST_FILE="/tmp/wazuh-collector-hardening-test.py"

if [ -e "$TEST_FILE" ]; then
    echo "ERROR: Test file already exists. No changes made."
    exit 1
fi

cp /usr/local/lib/wazuh-collector/collector.py "$TEST_FILE"
chmod 600 "$TEST_FILE"

echo "===== TEST COPY ====="
stat -c 'Owner=%U Group=%G Mode=%a Size=%s' "$TEST_FILE"

echo
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py \
  "$TEST_FILE"
