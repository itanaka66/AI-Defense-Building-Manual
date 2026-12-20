# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 7: Calling It from VM 230
# Section: 7.2 Rejecting Input
# Run on: VM 230
# Script 7 of chapter 7 in this part

printf '%s' '{"action":"dry_run","ip":"8.8.8.8","ttl":300,"command":"id"}' | sudo -u ai-defense ssh -T -i /etc/ai-defense-manager/credentials/firewall-executor_ed25519 -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/etc/ai-defense-manager/credentials/firewall-executor_known_hosts firewall-executor@192.168.0.250
