# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 163 — Chapter 3: Checking
# Section: 3.3 The Path from VM 230
# Run on: VM 230
# Script 8 of chapter 3 in this part

printf '%s' '{"action":"dry_run","ip":"1.1.1.1","ttl":300}' | ssh -T -i /etc/ai-defense-manager/credentials/firewall-executor_ed25519 -o BatchMode=yes -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/etc/ai-defense-manager/credentials/firewall-executor_known_hosts firewall-executor@192.168.0.250
