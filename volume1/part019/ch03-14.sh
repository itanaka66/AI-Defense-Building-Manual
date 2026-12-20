# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.8 Tests of the Content Sent (Mock)
# Run on: ai-defense-manager VM 230 (root)
# Script 14 of chapter 3 in this part

cd /opt/ai-defense-manager && sed -n '1,240p' app/schemas/analysis.py && sed -n '1,240p' app/schemas/security_event.py && sed -n '1,260p' app/schemas/analysis_proposal.py
