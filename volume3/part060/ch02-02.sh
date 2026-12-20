# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 2: Making the 422 Response a Fixed Message
# Section: 2.2 Testing the Fix in an Independent Environment
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED VALIDATION SANITIZER TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict, Field
from starlette.middleware.exceptions import ExceptionMiddleware
from starlette.middleware.errors import ServerErrorMiddleware

class RequestModel(BaseModel):
    model_config = ConfigDict(extra="forbid")
    events: list[str] = Field(min_length=1, max_length=100)

app = FastAPI(debug=False)

@app.exception_handler(RequestValidationError)
async def sanitized_validation_error(
    request: Request,
    exc: RequestValidationError,
):
    return JSONResponse(
        status_code=422,
        content={"detail": "Invalid request"},
    )

@app.post("/test-validation")
async def test_validation(payload: RequestModel):
    return {"accepted": True}

wrapped = ServerErrorMiddleware(
    ExceptionMiddleware(app, handlers=app.exception_handlers, debug=False),
    debug=False,
)

body = json.dumps({
    "events": [],
    "internal_probe": "VALIDATION_SECRET_MARKER"
}).encode()

messages = []
scope = {
    "type": "http",
    "asgi": {"version": "3.0", "spec_version": "2.3"},
    "http_version": "1.1",
    "method": "POST",
    "scheme": "http",
    "path": "/test-validation",
    "raw_path": b"/test-validation",
    "query_string": b"",
    "root_path": "",
    "headers": [
        (b"content-type", b"application/json"),
        (b"content-length", str(len(body)).encode()),
    ],
    "client": ("127.0.0.1", 12345),
    "server": ("127.0.0.1", 8000),
}

sent = False

async def receive():
    global sent
    if not sent:
        sent = True
        return {"type": "http.request", "body": body, "more_body": False}
    return {"type": "http.disconnect"}

async def send(message):
    messages.append(message)

asyncio.run(wrapped(scope, receive, send))

start = next(m for m in messages if m["type"] == "http.response.start")
response_body = b"".join(
    m.get("body", b"")
    for m in messages
    if m["type"] == "http.response.body"
)
text = response_body.decode("utf-8", errors="replace")

try:
    parsed = json.loads(text)
except json.JSONDecodeError:
    parsed = {}

print("HTTP_STATUS=", start["status"])
print("RESPONSE=", json.dumps(parsed, ensure_ascii=False))
print("SECRET_MARKER_IN_RESPONSE=", "VALIDATION_SECRET_MARKER" in text)
print("EXTRA_INPUT_VALUE_IN_RESPONSE=", "internal_probe" in text)
print("TRACEBACK_IN_RESPONSE=", "Traceback" in text)
print("SANITIZER_TEST=", "PASS" if (
    start["status"] == 422
    and parsed == {"detail": "Invalid request"}
    and "VALIDATION_SECRET_MARKER" not in text
    and "internal_probe" not in text
    and "Traceback" not in text
) else "FAIL")
PY

echo
echo "PRODUCTION_SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
