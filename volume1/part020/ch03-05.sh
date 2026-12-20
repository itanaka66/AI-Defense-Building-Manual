# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 3: Masking the Saved Summaries Too
# Section: 3.2 Backup
# Run on: ai-defense-manager VM 230 (root)
# Script 5 of chapter 3 in this part

cd /opt/ai-defense-manager && mkdir -p /root/ai-defense-backup-privacy-sqlite-20261121 && cp -a app/services/ai_analysis.py app/services/analysis_history.py /root/ai-defense-backup-privacy-sqlite-20261121/ && sha256sum app/services/ai_analysis.py app/services/analysis_history.py
