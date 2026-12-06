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
