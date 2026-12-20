# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 206 — Chapter 1: Request Format and Expiry
# Run on: VM 230
# Script 1 of chapter 1 in this part

printf '%s\n' '{"action":"claim","operation_id":"11111111-1111-4111-8111-111111111111","request_digest":"aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","claim_id":"22222222-2222-4222-8222-222222222222"}' | sudo -u ai-defense /usr/bin/ssh -i /opt/ai-defense-manager/data/firewall-executor-test_ed25519 -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/opt/ai-defense-manager/data/firewall-executor-test_known_hosts -o BatchMode=yes -o ConnectTimeout=10 -T firewall-executor-test@192.168.0.250
