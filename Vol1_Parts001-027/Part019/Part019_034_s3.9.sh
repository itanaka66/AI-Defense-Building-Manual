cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/ai_analysis.py")
lines = path.read_text(encoding="utf-8").splitlines()

matches = [
    i for i, line in enumerate(lines)
    if "refresh[_-]?token" in line and line.strip().startswith('r"""')
]

if len(matches) != 1:
    raise SystemExit(f"PATCH_ABORTED: expected one regex line, found {len(matches)}")

lines[matches[0]] = (
    r'''        r"""(?i)\b(?:password|passwd|pwd|secret|api[_-]?key|access[_-]?token|refresh[_-]?token)\b\s*[:=]\s*(?:"[^"]*"|'[^']*'|[^\s,;<>]+)""",'''
)

path.write_text("\n".join(lines) + "\n", encoding="utf-8")
print("QUOTED_SECRET_REDACTION_PATCH: OK")
PY
