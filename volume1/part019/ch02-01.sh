# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 2: Sending Only Six Fields to the LLM
# Section: 2.1 Backup
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 2 in this part

cp -a /opt/ai-defense-manager/app/services/ai_analysis.py /root/ai-analysis-backup-20261121.py && sha256sum /opt/ai-defense-manager/app/services/ai_analysis.py /root/ai-analysis-backup-20261121.py
