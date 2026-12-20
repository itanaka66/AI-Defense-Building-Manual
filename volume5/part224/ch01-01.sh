# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 224 — Chapter 1: Placing the Public Key
# Run on: VM 230
# Script 1 of chapter 1 in this part

if [ -e /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub ]; then stat -c '%F %U:%G %a %s bytes %n' /etc/ai-defense-manager/credentials/firewall-evidence-ed25519.pub; else echo 'PUBLIC_KEY_FILE_NOT_FOUND'; fi
