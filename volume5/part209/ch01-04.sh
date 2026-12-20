# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 209 — Chapter 1: The Test SSH Key
# Section: 1.2 Registering the Public Key
# Run on: LXC401
# Script 4 of chapter 1 in this part

printf '%s\n' 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINPjNJ0koJ/rN2Diid4WCBfsFrX5nrHFk0OFwC5Qe7dQ ai-defense-manager-isolated-test' | sudo tee -a /var/lib/firewall-executor-test/.ssh/authorized_keys > /dev/null && sudo chown firewall-executor-test:firewall-executor-test /var/lib/firewall-executor-test/.ssh/authorized_keys && sudo chmod 600 /var/lib/firewall-executor-test/.ssh/authorized_keys
