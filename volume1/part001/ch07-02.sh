# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 7: Installing Wazuh
# Section: 7.2 Downloading the Installer
# Run on: security-core VM 220 (root)
# Script 2 of chapter 7 in this part

mkdir -p /root/wazuh-install
chmod 700 /root/wazuh-install
cd /root/wazuh-install

curl -fSLO https://packages.wazuh.com/4.14/wazuh-install.sh
chmod 700 wazuh-install.sh

ls -lh wazuh-install.sh
sha256sum wazuh-install.sh
head -n 5 wazuh-install.sh
