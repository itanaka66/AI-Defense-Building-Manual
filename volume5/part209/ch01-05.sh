# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 209 — Chapter 1: The Test SSH Key
# Section: 1.3 Sending status
# Run on: VM 230
# Script 5 of chapter 1 in this part

printf '%s\n' '{"action":"status"}' | sudo ssh -T -i /etc/ai-defense-manager/credentials/firewall-executor-test_ed25519 -o BatchMode=yes -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/etc/ai-defense-manager/credentials/firewall-executor_known_hosts -o ConnectTimeout=5 -o ClearAllForwardings=yes firewall-executor-test@192.168.0.250
