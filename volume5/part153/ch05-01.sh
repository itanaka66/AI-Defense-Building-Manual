# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 5: SSH Settings
# Section: 5.1 Registering the Public Key
# Run on: LXC401
# Script 1 of chapter 5 in this part

printf '%s\n' 'from="192.168.0.221",restrict,command="/usr/bin/sudo -n /usr/local/libexec/firewall-executor" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINULsQOTtVE8QP3vYiTFcgUm2YKIKA25AR1ujSMd7Ekr ai-defense-manager-to-firewall-executor' > /var/lib/firewall-executor/.ssh/authorized_keys && chown firewall-executor:firewall-executor /var/lib/firewall-executor/.ssh/authorized_keys && chmod 600 /var/lib/firewall-executor/.ssh/authorized_keys
