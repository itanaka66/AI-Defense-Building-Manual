# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 6: Minimal ACLs on the Per-Day Directories
# Section: 6.4 Inheritance by Future Year and Month Directories
# Run on: security-core VM 220 (root)
# Script 5 of chapter 6 in this part

set -e

TEST_DIR=$(mktemp -d /var/ossec/logs/alerts/.acl-inheritance-test.XXXXXX)
trap 'rm -rf "$TEST_DIR"' EXIT

setfacl -m u:wazuh-collector:r-x "$TEST_DIR"

mkdir -p "$TEST_DIR/2027/Jan"
touch "$TEST_DIR/2027/Jan/test.json"

echo "=== COLLECTOR ACCESS TEST ==="

sudo -u wazuh-collector test -r "$TEST_DIR" &&
  echo "PASS: test root readable"

sudo -u wazuh-collector test -x "$TEST_DIR" &&
  echo "PASS: test root searchable"

sudo -u wazuh-collector test -r "$TEST_DIR/2027" &&
  echo "PASS: future year directory readable"

sudo -u wazuh-collector test -r "$TEST_DIR/2027/Jan" &&
  echo "PASS: future month directory readable"

sudo -u wazuh-collector test -r "$TEST_DIR/2027/Jan/test.json" &&
  echo "PASS: future JSON file readable"

sudo -u wazuh-collector test -x "$TEST_DIR/2027/Jan" &&
  echo "PASS: future month directory searchable"

echo "PASS: all ACL inheritance access tests"
