# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 14: Installing on LXC 103 (lxc-prometheus)
# Section: 14.11 Starting the Agent
# Run on: inside LXC 103 (root@lxc-prometheus)
# Script 10 of chapter 14 in this part

systemctl enable --now wazuh-agent

systemctl status wazuh-agent --no-pager
