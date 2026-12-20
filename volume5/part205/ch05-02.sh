# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 5: Sending status
# Run on: VM 230
# Script 2 of chapter 5 in this part

printf '%s\n' '{"action":"status"}' | sudo -u ai-defense /usr/bin/ssh -i /opt/ai-defense-manager/data/firewall-executor-test_ed25519 -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/opt/ai-defense-manager/data/firewall-executor-test_known_hosts -o BatchMode=yes -o ConnectTimeout=10 -T firewall-executor-test@192.168.0.250
