# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 3: Masking the Saved Summaries Too
# Section: 3.5 Checking the Diff
# Run on: ai-defense-manager VM 230 (root)
# Script 10 of chapter 3 in this part

cd /opt/ai-defense-manager && diff -u /root/ai-defense-backup-privacy-sqlite-20261121/ai_analysis.py app/services/ai_analysis.py; diff -u /root/ai-defense-backup-privacy-sqlite-20261121/analysis_history.py app/services/analysis_history.py; echo "----- SHARED SANITIZER -----"; sed -n '1,120p' app/services/event_sanitizer.py
