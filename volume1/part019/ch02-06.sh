# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 2: Sending Only Six Fields to the LLM
# Section: 2.4 Checking by Running It (Mock)
# Run on: ai-defense-manager VM 230 (root)
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager && sed -n '1,260p' app/schemas/analysis_proposal.py && sed -n '1,220p' app/schemas/security_event.py
