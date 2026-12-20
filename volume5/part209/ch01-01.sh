# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 209 — Chapter 1: The Test SSH Key
# Section: 1.1 Creating the Key
# Run on: VM 230
# Script 1 of chapter 1 in this part

sudo ssh-keygen -t ed25519 -N '' -C 'ai-defense-manager-isolated-test' -f /etc/ai-defense-manager/credentials/firewall-executor-test_ed25519
