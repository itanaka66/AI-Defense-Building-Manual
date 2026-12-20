# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 184 — Chapter 3: The Entry Point over SSH
# Section: 3.1 Checking the SSH Settings
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && grep -RInE 'firewall-executor|known_hosts|IdentityFile|StrictHostKeyChecking|192\.168\.0\.250' app config .env 2>/dev/null | head -100
