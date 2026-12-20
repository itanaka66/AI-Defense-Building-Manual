# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 171 — Chapter 2: Calling lookup over the Production Path
# Run on: VM 230
# Script 1 of chapter 2 in this part

printf '%s' '{"action":"lookup","operation_id":"00000000-0000-4000-8000-000000000001","request_digest":"0000000000000000000000000000000000000000000000000000000000000000"}' | runuser -u ai-defense -- /usr/bin/ssh -T -i /etc/ai-defense-manager/credentials/firewall-executor_ed25519 -o BatchMode=yes -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/etc/ai-defense-manager/credentials/firewall-executor_known_hosts -o ConnectTimeout=5 -o ClearAllForwardings=yes firewall-executor@192.168.0.250
