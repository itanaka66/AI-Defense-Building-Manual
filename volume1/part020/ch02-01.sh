# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 20 — Chapter 2: Adding an Instruction About Confidence
# Section: 2.1 Fixing SYSTEM_PROMPT
# Run on: ai-defense-manager VM 230 (root)
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && cp -a app/services/ai_analysis.py /root/ai-analysis-backup-confidence-20261121.py && ./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/ai_analysis.py")
source = path.read_text()

old = """Return exactly one JSON object matching the supplied JSON Schema.

Never recommend blocking private, local, or internal IP addresses."""

new = """Return exactly one JSON object matching the supplied JSON Schema.

The confidence field must be a decimal number between 0.0 and 1.0.
Never express confidence as a percentage from 0 to 100.
For example, use 0.85 instead of 85.

Never recommend blocking private, local, or internal IP addresses."""

if source.count(old) != 1:
    raise SystemExit("ERROR: Expected prompt section not found exactly once. No changes made.")

path.write_text(source.replace(old, new))
print("SYSTEM_PROMPT_UPDATE: OK")
PY
diff -u /root/ai-analysis-backup-confidence-20261121.py app/services/ai_analysis.py
