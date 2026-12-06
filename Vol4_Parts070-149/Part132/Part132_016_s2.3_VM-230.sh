# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add 2 boundary tests for invalid Content-Length
# Changes: only the shadow's tests/test_request_body_limit.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_request_body_limit.py")
source = path.read_text()

anchor = '\n\nif __name__ == "__main__":\n    unittest.main()\n'

addition = '''

    async def test_invalid_content_length_within_limit_is_accepted(self):
        app = RecordingApp()
        self.scope["headers"] = [(b"content-length", b"abc")]
        sent = await self.invoke(
            RequestBodyLimitMiddleware(app, 4),
            [{"type": "http.request", "body": b"abcd", "more_body": False}],
        )

        self.assertEqual(sent[0]["status"], 200)
        self.assertEqual(app.body, b"abcd")

    async def test_invalid_content_length_over_limit_returns_413(self):
        app = RecordingApp()
        self.scope["headers"] = [(b"content-length", b"abc")]
        sent = await self.invoke(
            RequestBodyLimitMiddleware(app, 4),
            [{"type": "http.request", "body": b"abcde", "more_body": False}],
        )

        self.assertEqual(sent[0]["status"], 413)
        self.assertEqual(app.calls, 0)
'''

if source.count(anchor) != 1:
    raise SystemExit("挿入位置が一意でないため、変更していません")

path.write_text(source.replace(anchor, addition + anchor, 1))
print("Added 2 invalid Content-Length tests")
PY
