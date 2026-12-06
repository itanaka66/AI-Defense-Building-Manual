python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-relay/relay.py")
s = p.read_text()
old = '''        params = parse_qs(parsed.query, strict_parsing=True)
        if set(params) - {"limit", "since_minutes"}:
'''
new = '''        try:
            params = parse_qs(parsed.query, strict_parsing=True)
        except ValueError:
            self.send_json(400, {"error": "invalid_query"})
            return

        if set(params) - {"limit", "since_minutes"}:
'''
if old not in s:
    raise SystemExit("EXPECTED_CODE_NOT_FOUND; FILE_UNCHANGED")
p.write_text(s.replace(old, new, 1))
print("QUERY_VALIDATION_HARDENED")
PY
