# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 2: systemd
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- sh -c 'test -r /etc/ai-defense-manager/credentials/firewall-executor_ed25519 && test -r /etc/ai-defense-manager/credentials/firewall-executor_known_hosts && test -r /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub && echo AI_DEFENSE_CREDENTIAL_READ_PASS' && ssh-keygen -y -f /etc/ai-defense-manager/credentials/firewall-executor_ed25519 >/dev/null && echo PRODUCTION_SSH_PRIVATE_KEY_VALID && ssh-keygen -F 192.168.0.250 -f /etc/ai-defense-manager/credentials/firewall-executor_known_hosts >/dev/null && echo PRODUCTION_KNOWN_HOST_ENTRY_PASS && openssl pkey -pubin -in /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub -noout && echo PRODUCTION_EVIDENCE_PUBLIC_KEY_VALID
