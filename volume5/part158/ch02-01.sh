# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 158 — Chapter 2: Fixing the Approval Process
# Section: 2.1 Saving Before the Change
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && cp -a app/services/action_approval.py app/services/action_approval.py.pre-authorization-ids-20261212 && cp -a app/api/approvals.py app/api/approvals.py.pre-authorization-ids-20261212
