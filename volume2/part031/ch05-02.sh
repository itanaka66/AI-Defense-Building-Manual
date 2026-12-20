# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 5: Testing That the ACL Is Inherited
# Section: 5.2 A New Month Directory
# Run on: VM 220
# Script 2 of chapter 5 in this part

d=$(runuser -u wazuh -- mktemp -d /var/ossec/logs/alerts/2026/.acl-month-test.XXXXXX)
echo "TEST_DIR=$d"
chmod 750 "$d"
echo "===== NEW DIRECTORY ACL ====="
getfacl -p "$d"
runuser -u wazuh -- sh -c 'umask 0027; : > "$1/test.json"' sh "$d"
echo "===== NEW FILE ACL ====="
getfacl -p "$d/test.json"
runuser -u wazuh-collector -- test -r "$d/test.json"
echo "COLLECTOR_READ_TEST_EXIT=$?"
rm -f "$d/test.json"
rmdir "$d"
echo "TEST_DIRECTORY_REMOVED"
