# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 5: Testing That the ACL Is Inherited
# Section: 5.1 A New File
# Run on: VM 220
# Script 1 of chapter 5 in this part

f=$(runuser -u wazuh -- mktemp /var/ossec/logs/alerts/2026/Nov/.acl-inherit-test.XXXXXX)
echo "TEST_FILE=$f"
chmod 640 "$f"
echo "===== ACL ====="
getfacl -p "$f"
echo "===== READ TEST ====="
runuser -u wazuh-collector -- test -r "$f"
echo "COLLECTOR_READ_TEST_EXIT=$?"
rm -f "$f"
echo "TEST_FILE_REMOVED"
