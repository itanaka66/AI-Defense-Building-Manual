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
