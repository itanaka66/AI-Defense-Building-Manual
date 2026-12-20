# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 14: Installing on LXC 103 (lxc-prometheus)
# Section: 14.5 Registering the Signing Key
# Run on: inside LXC 103 (root@lxc-prometheus)
# Script 5 of chapter 14 in this part

set -e
apt-get update
apt-get install -y curl gnupg

curl -fsSL https://packages.wazuh.com/key/GPG-KEY-WAZUH \
  | gpg --dearmor -o /usr/share/keyrings/wazuh.gpg

chmod 644 /usr/share/keyrings/wazuh.gpg

echo "Wazuh signing key installed."
