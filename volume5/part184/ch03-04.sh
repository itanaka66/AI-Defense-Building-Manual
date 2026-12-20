# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 184 — Chapter 3: The Entry Point over SSH
# Section: 3.4 The Check-Only Operation
# Run on: VM 230
# Script 4 of chapter 3 in this part

printf '%s' '{"action":"dry_run","ip":"8.8.8.8","ttl":60}' | /usr/bin/ssh -T -i /etc/ai-defense-manager/credentials/firewall-executor_ed25519 -o BatchMode=yes -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/etc/ai-defense-manager/credentials/firewall-executor_known_hosts -o ConnectTimeout=5 -o ClearAllForwardings=yes firewall-executor@192.168.0.250
