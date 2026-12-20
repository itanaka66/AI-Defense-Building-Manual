# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 208 — Chapter 2: Checking with Real Signatures
# Section: 2.2 Fixing File Permissions
# Run on: VM 230
# Script 5 of chapter 2 in this part

chown root:ai-defense /opt/ai-defense-manager/app/services/execution_gateway.py && chmod 640 /opt/ai-defense-manager/app/services/execution_gateway.py && stat -c '%U:%G %a %n' /opt/ai-defense-manager/app/services/execution_gateway.py
