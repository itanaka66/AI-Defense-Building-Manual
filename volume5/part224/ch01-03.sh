# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 224 — Chapter 1: Placing the Public Key
# Run on: VM 230
# Script 3 of chapter 1 in this part

if [ -f /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub ]; then stat -c '%U:%G %a %s %n' /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub; else echo 'PUBLIC_KEY_FILE_NOT_FOUND'; fi
