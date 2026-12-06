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
