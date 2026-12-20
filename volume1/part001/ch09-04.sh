# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 9: Changing the admin Password
# Section: 9.3 Reissuing the Password (Without Showing It on Screen)
# Run on: security-core VM 220 (root)
# Script 4 of chapter 9 in this part

umask 077
bash /usr/share/wazuh-indexer/plugins/opensearch-security/tools/wazuh-passwords-tool.sh -u admin > /root/admin-password-rotation.log 2>&1

echo "Exit code: $?"
grep -E 'INFO: Updating|backup|Filebeat|WARNING|ERROR' /root/admin-password-rotation.log
