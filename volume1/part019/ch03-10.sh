# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.6 Masking the Summary
# Run on: ai-defense-manager VM 230 (root)
# Script 10 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/ai_analysis.py")
text = path.read_text(encoding="utf-8")

if "def _sanitize_event_summary(" in text:
    raise SystemExit("PATCH_ABORTED: sanitizer already exists")

marker = "\n\nclass AIAnalysisError(Exception):\n    pass\n"

helper = r'''

def _sanitize_event_summary(value: str) -> str:
    """Redact common secrets and personal identifiers before LLM submission."""
    import ipaddress
    import re

    if not isinstance(value, str):
        return "[REDACTED_EVENT]"

    # Remove control characters that can interfere with prompt boundaries.
    value = "".join(
        char if char.isprintable() or char in "\t " else " "
        for char in value
    )

    # Authorization credentials.
    value = re.sub(
        r"(?i)\bBearer\s+[A-Za-z0-9._~+/=-]+",
        "Bearer [REDACTED_SECRET]",
        value,
    )

    # Common secret assignments.
    value = re.sub(
        r"""(?i)\b(?:password|passwd|pwd|secret|api[_-]?key|access[_-]?token|refresh[_-]?token)\b\s*[:=]\s*["']?[^\s,;"'<>]+""",
        "[REDACTED_SECRET]",
        value,
    )

    # Recognizable provider key formats.
    value = re.sub(r"\bAKIA[0-9A-Z]{16}\b", "[REDACTED_SECRET]", value)
    value = re.sub(
        r"\bgh[pousr]_[A-Za-z0-9]{20,}\b",
        "[REDACTED_SECRET]",
        value,
    )
    value = re.sub(r"\bsk-[A-Za-z0-9_-]{20,}\b", "[REDACTED_SECRET]", value)

    # Email addresses.
    value = re.sub(
        r"(?i)\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b",
        "[REDACTED_EMAIL]",
        value,
    )

    # Replace valid IPv4/IPv6 literals, leaving surrounding punctuation intact.
    candidates = re.compile(
        r"(?<![A-Za-z0-9_])(?:"
        r"(?:\d{1,3}\.){3}\d{1,3}"
        r"|"
        r"[0-9A-Fa-f:]{2,}"
        r")(?![A-Za-z0-9_])"
    )

    def redact_ip(match):
        candidate = match.group(0)
        try:
            ipaddress.ip_address(candidate)
        except ValueError:
            return candidate
        return "[REDACTED_IP]"

    value = candidates.sub(redact_ip, value)

    return value[:512] if value.strip() else "[REDACTED_EVENT]"
'''

if marker not in text:
    raise SystemExit("PATCH_ABORTED: insertion point not found")

text = text.replace(marker, helper + marker, 1)

old = '"event_summary": event.event_summary,'
new = '"event_summary": _sanitize_event_summary(event.event_summary),'

if old not in text:
    raise SystemExit("PATCH_ABORTED: event_summary payload field not found")

text = text.replace(old, new, 1)
path.write_text(text, encoding="utf-8")
print("LLM_SUMMARY_SANITIZER_PATCH: OK")
PY
