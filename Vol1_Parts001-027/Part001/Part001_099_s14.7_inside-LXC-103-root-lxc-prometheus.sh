echo "===== WAZUH AGENT CANDIDATE ====="
apt-cache policy wazuh-agent

echo "===== PACKAGE DEPENDENCIES ====="
apt-cache show wazuh-agent=4.14.10-1 | grep -E '^(Package|Version|Architecture|Depends|Installed-Size):'
