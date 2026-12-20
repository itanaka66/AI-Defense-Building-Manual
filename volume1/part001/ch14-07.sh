# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 14: Installing on LXC 103 (lxc-prometheus)
# Section: 14.7 Checking the Candidate Version and Dependencies
# Run on: inside LXC 103 (root@lxc-prometheus)
# Script 7 of chapter 14 in this part

echo "===== WAZUH AGENT CANDIDATE ====="
apt-cache policy wazuh-agent

echo "===== PACKAGE DEPENDENCIES ====="
apt-cache show wazuh-agent=4.14.10-1 | grep -E '^(Package|Version|Architecture|Depends|Installed-Size):'
