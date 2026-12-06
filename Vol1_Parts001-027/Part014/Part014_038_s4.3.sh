python3 - <<'PY'
from pathlib import Path

p = Path("/opt/ai-defense-relay/relay.py")
s = p.read_text()
old = '''        try:
            params = parse_qs(parsed.query, strict_parsing=True)
        except ValueError:
'''
new = '''        if len(parsed.query) > 128:
            self.send_json(400, {"error": "query_too_long"})
            return

        try:
            params = parse_qs(
                parsed.query, strict_parsing=True, max_num_fields=2
            )
        except ValueError:
'''
if old not in s:
    raise SystemExit("EXPECTED_CODE_NOT_FOUND; FILE_UNCHANGED")
p.write_text(s.replace(old, new, 1))
print("QUERY_LENGTH_AND_FIELD_LIMITS_ADDED")
PY
