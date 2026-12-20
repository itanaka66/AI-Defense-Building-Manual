# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 209 — Chapter 1: The Test SSH Key
# Section: 1.1 Creating the Key
# Run on: VM 230
# Script 3 of chapter 1 in this part

sudo stat -c '%U:%G %a %n' /etc/ai-defense-manager/credentials/firewall-executor-test_ed25519 /etc/ai-defense-manager/credentials/firewall-executor-test_ed25519.pub && sudo ssh-keygen -y -f /etc/ai-defense-manager/credentials/firewall-executor-test_ed25519 | ssh-keygen -lf -
