# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 6: Strengthening the Test Checks
# Section: 6.1 Checking What Was Sent in the Success Test
# Run on: VM 230
# Script 3 of chapter 6 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add HTTP request checks to the Wazuh relay success test
# Changes: only the shadow's test_wazuh_relay_http.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/tests/test_wazuh_relay_http.py")
source = path.read_text(encoding="utf-8")

old1 = '''        self.handler = None
        self.client_kwargs = {}

        def transport_handler(request):
            if self.handler is None:
                raise AssertionError("Unexpected HTTP request")
            return self.handler(request)
'''

new1 = '''        self.handler = None
        self.client_kwargs = {}
        self.requests = []

        def transport_handler(request):
            self.requests.append(request)
            if self.handler is None:
                raise AssertionError("Unexpected HTTP request")
            return self.handler(request)
'''

old2 = '''        self.assertEqual(events[0].source_ip, "192.0.2.10")
        self.assertEqual(
            self.client_kwargs["verify"],
'''

new2 = '''        self.assertEqual(events[0].source_ip, "192.0.2.10")
        self.assertEqual(len(self.requests), 1)
        request = self.requests[0]
        self.assertEqual(request.method, "GET")
        self.assertEqual(request.url.scheme, "https")
        self.assertEqual(request.url.host, "127.0.0.1")
        self.assertEqual(request.url.port, 8765)
        self.assertEqual(request.url.path, "/v1/alerts")
        self.assertEqual(
            request.headers["Authorization"],
            "Bearer test-token",
        )
        self.assertEqual(
            dict(request.url.params),
            {"limit": "10", "since_minutes": "30"},
        )
        self.assertEqual(
            self.client_kwargs["verify"],
'''

if source.count(old1) != 1:
    raise SystemExit("Edit aborted: transport_handler target is not unique")
if source.count(old2) != 1:
    raise SystemExit("Edit aborted: success test target is not unique")

updated = source.replace(old1, new1, 1).replace(old2, new2, 1)
path.write_text(updated, encoding="utf-8")
print("Update complete:", path)
PY
