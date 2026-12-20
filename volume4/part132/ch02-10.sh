# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 2: Tests for the Request Body Size Limit
# Section: 2.2 Making the Rejection Message Match the Limit
# Run on: VM 230
# Script 10 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the 413 response body when Content-Length is over the limit
# Changes: only the shadow's tests/test_request_body_limit.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_request_body_limit.py")
source = path.read_text()

old = '''    async def test_content_length_over_limit_returns_413(self):
        app = RecordingApp()
        self.scope["headers"] = [(b"content-length", b"5")]
        sent = await self.invoke(RequestBodyLimitMiddleware(app, 4), [])

        self.assertEqual(sent[0]["status"], 413)
        self.assertEqual(app.calls, 0)
'''

new = '''    async def test_content_length_over_limit_returns_413(self):
        app = RecordingApp()
        self.scope["headers"] = [(b"content-length", b"5")]
        sent = await self.invoke(RequestBodyLimitMiddleware(app, 4), [])

        self.assertEqual(sent[0]["status"], 413)
        self.assertEqual(
            sent[1]["body"],
            b'{"detail":"Request body exceeds 4 byte limit"}',
        )
        self.assertEqual(app.calls, 0)
'''

if source.count(old) != 1:
    raise SystemExit("Target function is not unique; no changes made")

path.write_text(source.replace(old, new, 1))
print("Shadow test assertion updated")
PY
