# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a test for client disconnect while receiving the body
# Changes: only the shadow's tests/test_request_body_limit.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_request_body_limit.py")
source = path.read_text()

anchor = '\n\nif __name__ == "__main__":\n    unittest.main()\n'

addition = '''

    async def test_client_disconnect_stops_body_processing(self):
        app = RecordingApp()
        sent = await self.invoke(
            RequestBodyLimitMiddleware(app, 4),
            [{"type": "http.disconnect"}],
        )

        self.assertEqual(app.calls, 0)
        self.assertEqual(sent, [])
'''

if source.count(anchor) != 1:
    raise SystemExit("挿入位置が一意でないため、変更していません")

path.write_text(source.replace(anchor, addition + anchor, 1))
print("Added client disconnect test")
PY
