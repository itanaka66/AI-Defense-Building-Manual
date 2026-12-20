# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 206 — Chapter 3: Looking Up the Right
# Run on: VM 230
# Script 1 of chapter 3 in this part

printf '%s\n' '{"action":"claim_lookup","operation_id":"44444444-4444-4444-8444-444444444444","request_digest":"cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"}' | sudo -u ai-defense /usr/bin/ssh -i /opt/ai-defense-manager/data/firewall-executor-test_ed25519 -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/opt/ai-defense-manager/data/firewall-executor-test_known_hosts -o BatchMode=yes -o ConnectTimeout=10 -T firewall-executor-test@192.168.0.250
