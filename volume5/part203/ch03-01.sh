# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 203 — Chapter 3: Checking That the Code Loads Under the Restrictions
# Run on: VM 230
# Script 1 of chapter 3 in this part

namei -l /opt/ai-defense-manager/app/services/firewall_claim_transport.py && printf '\n--- FILE ACL ---\n' && getfacl -p /opt/ai-defense-manager/app/services/firewall_claim_transport.py /opt/ai-defense-manager/app /opt/ai-defense-manager/app/services
