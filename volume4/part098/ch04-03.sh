# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 4: Investigating the Missing Japanese Characters
# Section: 4.1 The Sanitizer
# Run on: VM 230
# Script 3 of chapter 4 in this part

set -e

cd /opt/ai-defense-manager

echo "===== SANITIZER SOURCE ====="
sed -n '1,90p' app/services/event_sanitizer.py

echo
echo "===== UNICODE FIDELITY TEST ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_analysis_text

samples = [
    "\u901a\u77e5",
    "\u30b7\u30e3\u30c9\u30a6\u74b0\u5883\u306e\u7d71\u5408\u30c6\u30b9\u30c8\u7528\u901a\u77e5\u63d0\u6848",
]

for original in samples:
    result = sanitize_analysis_text(original, 2000)

    print("INPUT_REPR:", ascii(original))
    print("OUTPUT_REPR:", ascii(result))
    print("INPUT_CODEPOINTS:", [f"U+{ord(c):04X}" for c in original])
    print("OUTPUT_CODEPOINTS:", [f"U+{ord(c):04X}" for c in result])
    print("UNCHANGED:", original == result)
    print()
PY
