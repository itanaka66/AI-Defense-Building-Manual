# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 1: Checking Error Responses
# Section: 1.3 Testing Unhandled Exceptions
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED UNHANDLED EXCEPTION TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
from fastapi import FastAPI
from starlette.middleware.exceptions import ExceptionMiddleware
from starlette.middleware.errors import ServerErrorMiddleware

app = FastAPI(debug=False)

@app.get("/test-error")
async def test_error():
    raise RuntimeError("INTERNAL_SECRET_MARKER_DO_NOT_DISCLOSE")

wrapped = ServerErrorMiddleware(
    ExceptionMiddleware(app, handlers=app.exception_handlers, debug=False),
    debug=False,
)

messages = []
scope = {
    "type": "http",
    "asgi": {"version": "3.0", "spec_version": "2.3"},
    "http_version": "1.1",
    "method": "GET",
    "scheme": "http",
    "path": "/test-error",
    "raw_path": b"/test-error",
    "query_string": b"",
    "root_path": "",
    "headers": [],
    "client": ("127.0.0.1", 12345),
    "server": ("127.0.0.1", 8000),
}

async def receive():
    return {"type": "http.request", "body": b"", "more_body": False}

async def send(message):
    messages.append(message)

try:
    awaitable = wrapped(scope, receive, send)
    asyncio.run(awaitable)
except RuntimeError:
    pass

start = next(m for m in messages if m["type"] == "http.response.start")
body = b"".join(
    m.get("body", b"")
    for m in messages
    if m["type"] == "http.response.body"
)

text = body.decode("utf-8", errors="replace")
print("HTTP_STATUS=", start["status"])
print("RESPONSE_IS_JSON=", bool(text) and text.lstrip().startswith("{"))
print("INTERNAL_MARKER_IN_RESPONSE=", "INTERNAL_SECRET_MARKER" in text)
print("TRACEBACK_IN_RESPONSE=", "Traceback" in text)
print("GENERIC_500_RESPONSE=", start["status"] == 500 and "Internal Server Error" in text)
PY

echo
echo "PRODUCTION_SERVICE_TOUCHED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
