# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 3: Secrets Passed by systemd
# Section: 3.1 Where They Are Kept
# Run on: security-core VM 220 (root)
# Script 1 of chapter 3 in this part

stat -c '%A %a %U:%G %n' /etc/ai-defense-relay /etc/ai-defense-relay/ca.crt /etc/ai-defense-relay/ca.key /etc/ai-defense-relay/server.crt /etc/ai-defense-relay/server.key /etc/ai-defense-relay/api.token /root/ai-defense-reader.password
