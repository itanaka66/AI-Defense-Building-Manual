# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 154 — Chapter 3: The Production Table and Related Settings
# Section: 3.4 Permissions of the State Directory
# Run on: VM 230
# Script 7 of chapter 3 in this part

printf '%s' '{"action":"status"}' | sudo -u ai-defense ssh -T -i /etc/ai-defense-manager/credentials/firewall-executor_ed25519 -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/etc/ai-defense-manager/credentials/firewall-executor_known_hosts firewall-executor@192.168.0.250
