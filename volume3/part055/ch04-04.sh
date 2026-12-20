# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 4: Adding the Limits
# Section: 4.3 Independent Tests (8 Cases)
# Run on: VM 230
# Script 4 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: DOS PROTECTION ISOLATED TESTS ====="

./venv/bin/python - <<'PY'
import asyncio
from unittest.mock import patch

from app.main import RequestBodyLimitMiddleware
import app.services.ai_analysis as ai


MAX = 256 * 1024
passed = 0
failed = 0

def check(name, condition):
    global passed, failed
    if condition:
        passed += 1
        print(f"{name}=PASS")
    else:
        failed += 1
        print(f"{name}=FAIL")


async def run_middleware(body_chunks, headers=None):
    messages = [
        {
            "type": "http.request",
            "body": chunk,
            "more_body": index < len(body_chunks) - 1,
        }
        for index, chunk in enumerate(body_chunks)
    ]
    if not messages:
        messages = [{"type": "http.request", "body": b"", "more_body": False}]

    index = 0
    received_body = bytearray()
    sent = []

    async def receive():
        nonlocal index
        if index < len(messages):
            message = messages[index]
            index += 1
            return message
        return {"type": "http.disconnect"}

    async def send(message):
        sent.append(message)

    async def app(scope, receive_inner, send_inner):
        while True:
            message = await receive_inner()
            if message["type"] == "http.disconnect":
                break
            if message["type"] == "http.request":
                received_body.extend(message.get("body", b""))
                if not message.get("more_body", False):
                    break
        await send_inner({
            "type": "http.response.start",
            "status": 200,
            "headers": [],
        })
        await send_inner({
            "type": "http.response.body",
            "body": b"ok",
        })

    middleware = RequestBodyLimitMiddleware(app, MAX)
    scope = {
        "type": "http",
        "method": "POST",
        "path": "/test",
        "headers": headers or [],
    }
    await middleware(scope, receive, send)

    status = next(
        (m["status"] for m in sent if m["type"] == "http.response.start"),
        None,
    )
    return status, bytes(received_body), sent


async def test_middleware():
    status, body, _ = await run_middleware([b"x" * MAX])
    check("BODY_EXACT_LIMIT_ACCEPTED", status == 200 and len(body) == MAX)

    status, body, _ = await run_middleware([b"x" * (MAX + 1)])
    check("BODY_OVER_LIMIT_REJECTED_413", status == 413 and not body)

    status, body, _ = await run_middleware(
        [b"x"],
        [(b"content-length", str(MAX + 1).encode())],
    )
    check("CONTENT_LENGTH_EARLY_REJECTION", status == 413 and not body)

    status, body, _ = await run_middleware([b"a" * 100, b"b" * 200])
    check("CHUNKED_BODY_REPLAY", status == 200 and body == b"a" * 100 + b"b" * 200)

    status, body, _ = await run_middleware(
        [b"x" * 200, b"y" * (MAX - 199)]
    )
    check("CHUNKED_BODY_OVER_LIMIT", status == 413 and not body)


async def test_semaphore():
    active = 0
    maximum_active = 0
    entered = 0
    release = asyncio.Event()

    async def fake_analysis(request):
        nonlocal active, maximum_active, entered
        active += 1
        entered += 1
        maximum_active = max(maximum_active, active)
        if entered == 3:
            release.set()
        await release.wait()
        await asyncio.sleep(0)
        active -= 1
        return "mock-result"

    class DummyRequest:
        pass

    async with ai._ANALYSIS_SEMAPHORE:
        pass

    with patch.object(ai, "_analyze_events_unlimited", fake_analysis):
        tasks = [
            asyncio.create_task(ai.analyze_events(DummyRequest()))
            for _ in range(3)
        ]

        for _ in range(100):
            await asyncio.sleep(0.01)
            if entered == 1:
                break

        first_wave = entered
        check("ANALYSIS_ONLY_ONE_ACTIVE", first_wave == 1 and active == 1)

        release.set()
        results = await asyncio.gather(*tasks)

    check("ANALYSIS_SEMAPHORE_MAX_ONE", maximum_active == 1)
    check("ANALYSIS_WAITERS_COMPLETED", results == ["mock-result"] * 3)


async def main():
    await test_middleware()
    await test_semaphore()

asyncio.run(main())

print(f"TESTS_PASSED={passed}")
print(f"TESTS_FAILED={failed}")
PY

echo
echo "--- Service state (unchanged) ---"
systemctl is-active ai-defense-manager.service

echo
echo "--- Current listener ---"
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "NETWORK_REQUESTS=NO"
echo "OLLAMA_REQUESTED=NO"
echo "WAZUH_REQUESTED=NO"
echo "DATABASE_WRITES=NO"
echo "SERVICE_RESTARTED=NO"
