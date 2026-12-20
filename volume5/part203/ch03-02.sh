# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 203 — Chapter 3: Checking That the Code Loads Under the Restrictions
# Run on: VM 230
# Script 2 of chapter 3 in this part

chgrp ai-defense /opt/ai-defense-manager/app/services/firewall_claim_transport.py && chmod 0640 /opt/ai-defense-manager/app/services/firewall_claim_transport.py && stat -c '%U:%G %a %n' /opt/ai-defense-manager/app/services/firewall_claim_transport.py
