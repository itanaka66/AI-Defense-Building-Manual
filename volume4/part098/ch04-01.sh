# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 4: Investigating the Missing Japanese Characters
# Section: 4.1 The Sanitizer
# Run on: VM 230
# Script 1 of chapter 4 in this part

set -e

cd /opt/ai-defense-manager

echo "===== SANITIZER DEFINITION ====="
grep -R -n -B 5 -A 45 \
  --include='*.py' \
  'def sanitize_analysis_text' \
  app

echo
echo "===== SANITIZER REFERENCES ====="
grep -R -n \
  --include='*.py' \
  'sanitize_analysis_text' \
  app tests || true

echo
echo "===== REPORT AGENT CLEANING LOGIC ====="
grep -n -B 8 -A 35 \
  -E 'def _clean|sanitize_analysis_text|summary|reasoning' \
  app/agents/security_report.py
