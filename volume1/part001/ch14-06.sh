# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 14: Installing on LXC 103 (lxc-prometheus)
# Section: 14.6 Registering the APT Repository
# Run on: inside LXC 103 (root@lxc-prometheus)
# Script 6 of chapter 14 in this part

echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
  > /etc/apt/sources.list.d/wazuh.list

apt-get update
