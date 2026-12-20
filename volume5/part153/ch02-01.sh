# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 2: Creating a Dedicated Key on VM 230
# Section: 2.1 Creating the Key
# Run on: VM 230
# Script 1 of chapter 2 in this part

ssh-keygen -t ed25519 -a 100 -N '' -C 'ai-defense-manager-to-firewall-executor' -f /etc/ai-defense-manager/credentials/firewall-executor_ed25519
