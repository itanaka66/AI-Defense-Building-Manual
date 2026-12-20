# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 4: Adding the Limits
# Section: 4.6 Testing the Body Limit on the Running Server
# Run on: VM 230
# Script 8 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: LIVE HTTP BODY LIMIT VERIFICATION ====="

./venv/bin/python - <<'PY'
import http.client
import json

HOST = "127.0.0.1"
PORT = 8000
LIMIT = 256 * 1024
PATH = "/__dos_protection_test__"

passed = 0
failed = 0

def check(name, expected, actual):
    global passed, failed
    ok = expected == actual
    print(f"{name}={'PASS' if ok else 'FAIL'} EXPECTED={expected} ACTUAL={actual}")
    if ok:
        passed += 1
    else:
        failed += 1

def fixed_request(body, declared_length=None):
    conn = http.client.HTTPConnection(HOST, PORT, timeout=10)
    headers = {}
    if declared_length is not None:
        headers["Content-Length"] = str(declared_length)
    conn.request("POST", PATH, body=body, headers=headers)
    response = conn.getresponse()
    status = response.status
    response.read()
    conn.close()
    return status

def chunked_request(chunks):
    conn = http.client.HTTPConnection(HOST, PORT, timeout=10)
    conn.putrequest("POST", PATH)
    conn.putheader("Transfer-Encoding", "chunked")
    conn.endheaders()
    for chunk in chunks:
        conn.send(f"{len(chunk):X}\r\n".encode("ascii"))
        conn.send(chunk)
        conn.send(b"\r\n")
    conn.send(b"0\r\n\r\n")
    response = conn.getresponse()
    status = response.status
    response.read()
    conn.close()
    return status

check(
    "HTTP_BODY_EXACT_LIMIT",
    404,
    fixed_request(b"x" * LIMIT),
)

check(
    "HTTP_BODY_OVER_LIMIT",
    413,
    fixed_request(b"x" * (LIMIT + 1)),
)

check(
    "HTTP_CONTENT_LENGTH_EARLY_REJECTION",
    413,
    fixed_request(b"", declared_length=LIMIT + 1),
)

check(
    "HTTP_CHUNKED_BODY_WITHIN_LIMIT",
    404,
    chunked_request([b"a" * 100, b"b" * 200]),
)

check(
    "HTTP_CHUNKED_BODY_OVER_LIMIT",
    413,
    chunked_request([b"a" * 200, b"b" * (LIMIT - 199)]),
)

print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
PY

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service

echo
echo "--- Listener ---"
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "OLLAMA_REQUESTED=NO"
echo "WAZUH_REQUESTED=NO"
echo "DATABASE_WRITES=NO"
echo "SERVICE_RESTARTED=NO"
