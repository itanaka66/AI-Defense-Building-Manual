# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 7: Installing Wazuh
# Section: 7.1 Checking the Connection to the Distribution Server
# Run on: security-core VM 220 (root)
# Script 1 of chapter 7 in this part

getent hosts packages.wazuh.com
curl -I --max-time 15 https://packages.wazuh.com/4.14/wazuh-install.sh
