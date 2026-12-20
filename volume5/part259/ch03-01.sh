# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 259 — Chapter 3: inspect Without Authorization
# Run on: VM 230
# Script 1 of chapter 3 in this part

set +e
printf '%s\n' '{"action":"inspect","operation_id":"00000000-0000-4000-8000-000000000001","request_digest":"0000000000000000000000000000000000000000000000000000000000000000","claim_id":"00000000-0000-4000-8000-000000000002","nonce":"0000000000000000000000000000000000000000000000000000000000000000"}' | timeout 10s ssh -T -i /etc/ai-defense-manager/credentials/firewall-executor_ed25519 -o BatchMode=yes -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/etc/ai-defense-manager/credentials/firewall-executor_known_hosts -o ConnectTimeout=5 -o ClearAllForwardings=yes firewall-executor@192.168.0.250
rc=${PIPESTATUS[1]}
printf 'SSH_EXIT_CODE=%s\n' "$rc"
