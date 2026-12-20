# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 116 — Chapter 6: Verification Input
# Section: 6.1 Control Characters in the Reason
# Run on: VM 230
# Script 1 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check how verification reasons containing control characters are processed
# Changes: none (in-memory DB only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -c '
from app.services.event_sanitizer import sanitize_analysis_text

for value in ("line1\nline2", "line1\rline2", "line1\x00line2", "   "):
    print(repr(value), "=>", repr(sanitize_analysis_text(value, 1000)))
'
