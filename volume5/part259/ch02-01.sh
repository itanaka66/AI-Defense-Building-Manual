# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 259 — Chapter 2: Production SSH and Reading
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && printf '%s\n' '{"action":"status"}' | timeout 10s ssh -T -i /etc/ai-defense-manager/credentials/firewall-executor_ed25519 -o BatchMode=yes -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/etc/ai-defense-manager/credentials/firewall-executor_known_hosts -o ConnectTimeout=5 -o ClearAllForwardings=yes firewall-executor@192.168.0.250; rc=$?; printf 'SSH_STATUS_EXIT_CODE=%s\n' "$rc"
