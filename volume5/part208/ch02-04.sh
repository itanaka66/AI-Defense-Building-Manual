# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 208 — Chapter 2: Checking with Real Signatures
# Section: 2.2 Fixing File Permissions
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && namei -l /opt/ai-defense-manager/app/services/execution_gateway.py && stat -c '%U:%G %a %n' /opt /opt/ai-defense-manager /opt/ai-defense-manager/app /opt/ai-defense-manager/app/services /opt/ai-defense-manager/app/services/execution_gateway.py
