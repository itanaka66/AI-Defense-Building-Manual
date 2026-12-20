# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 116 — Chapter 6: Verification Input
# Section: 6.2 Evidence References
# Run on: VM 230
# Script 2 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check which formats the evidence reference input validation allows
# Changes: none (read-only; runs the sanitizer directly)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -c '
from app.services.event_sanitizer import sanitize_analysis_text

values = [
    "synthetic-evidence",
    "https://example.com/evidence/123",
    "http://internal-service/evidence",
    "file:///etc/passwd",
    "ftp://example.com/evidence",
    "javascript:alert(1)",
    "//internal-service/evidence",
]

for value in values:
    sanitized = sanitize_analysis_text(value, 2048)
    print(repr(value), "ACCEPTABLE_BY_SANITIZER" if sanitized == value else "REJECTED_OR_MODIFIED")
'
