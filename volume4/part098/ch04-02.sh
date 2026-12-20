# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 4: Investigating the Missing Japanese Characters
# Section: 4.1 The Sanitizer
# Run on: VM 230
# Script 2 of chapter 4 in this part

set -e

cd /opt/ai-defense-manager

echo "===== EVENT SANITIZER IMPLEMENTATION ====="
sed -n '1,95p' app/services/event_sanitizer.py

echo
echo "===== SANITIZER TESTS ====="
grep -R -n -B 3 -A 8 \
  --include='test_*.py' \
  -E 'sanitize_analysis_text|sanitize_event_summary|event_sanitizer' \
  tests || true

echo
echo "===== JAPANESE TEXT SANITIZATION ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_analysis_text

samples = [
    "シャドウ環境の統合テスト用通知提案",
    "通知",
    "通",
    "知",
    "シャドウ環境の統合テスト用知提案",
]

for value in samples:
    result = sanitize_analysis_text(value, 2000)
    print("INPUT :", repr(value))
    print("OUTPUT:", repr(result))
    print("UNCHANGED:", value == result)
    print()
PY
