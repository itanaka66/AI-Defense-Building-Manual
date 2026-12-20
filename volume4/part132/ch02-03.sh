# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 2: Tests for the Request Body Size Limit
# Section: 2.1 Creating the Tests
# Run on: VM 230
# Script 3 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create new dedicated tests for RequestBodyLimitMiddleware
# Changes: only creates the shadow's tests/test_request_body_limit.py

cat > /var/tmp/ai-defense-manager-shadow/tests/test_request_body_limit.py <<'PY'
import unittest

from app.main import RequestBodyLimitMiddleware


class RecordingApp:
    def __init__(self):
        self.calls = 0
        self.body = None
        self.received_receive = None

    async def __call__(self, scope, receive, send):
        self.calls += 1
        self.received_receive = receive

        if scope.get("type") != "http":
            return

        body = bytearray()
        while True:
            message = await receive()
            if message["type"] == "http.disconnect":
                return
            if message["type"] != "http.request":
                continue
            body.extend(message.get("body", b""))
            if not message.get("more_body", False):
                break

        self.body = bytes(body)
        await send({
            "type": "http.response.start",
            "status": 200,
            "headers": [],
        })
        await send({"type": "http.response.body", "body": b""})


class TestRequestBodyLimitMiddleware(unittest.IsolatedAsyncioTestCase):
    def setUp(self):
        self.scope = {"type": "http", "headers": []}

    async def invoke(self, middleware, messages):
        pending = iter(messages)
        sent = []

        async def receive():
            try:
                return next(pending)
            except StopIteration:
                return {"type": "http.disconnect"}

        async def send(message):
            sent.append(message)

        await middleware(self.scope, receive, send)
        return sent

    async def test_content_length_over_limit_returns_413(self):
        app = RecordingApp()
        self.scope["headers"] = [(b"content-length", b"5")]
        sent = await self.invoke(RequestBodyLimitMiddleware(app, 4), [])

        self.assertEqual(sent[0]["status"], 413)
        self.assertEqual(app.calls, 0)

    async def test_actual_body_over_limit_without_content_length_returns_413(self):
        app = RecordingApp()
        sent = await self.invoke(
            RequestBodyLimitMiddleware(app, 4),
            [{"type": "http.request", "body": b"abcde", "more_body": False}],
        )

        self.assertEqual(sent[0]["status"], 413)
        self.assertEqual(app.calls, 0)

    async def test_exact_limit_is_accepted(self):
        app = RecordingApp()
        self.scope["headers"] = [(b"content-length", b"4")]
        sent = await self.invoke(
            RequestBodyLimitMiddleware(app, 4),
            [
                {"type": "http.request", "body": b"abc", "more_body": True},
                {"type": "http.request", "body": b"d", "more_body": False},
            ],
        )

        self.assertEqual(sent[0]["status"], 200)
        self.assertEqual(app.body, b"abcd")

    async def test_multiple_chunks_over_limit_returns_413(self):
        app = RecordingApp()
        sent = await self.invoke(
            RequestBodyLimitMiddleware(app, 4),
            [
                {"type": "http.request", "body": b"ab", "more_body": True},
                {"type": "http.request", "body": b"cde", "more_body": False},
            ],
        )

        self.assertEqual(sent[0]["status"], 413)
        self.assertEqual(app.calls, 0)

    async def test_body_is_replayed_completely_without_content_length(self):
        app = RecordingApp()
        sent = await self.invoke(
            RequestBodyLimitMiddleware(app, 4),
            [
                {"type": "http.request", "body": b"ab", "more_body": True},
                {"type": "http.request", "body": b"cd", "more_body": False},
            ],
        )

        self.assertEqual(sent[0]["status"], 200)
        self.assertEqual(app.body, b"abcd")

    async def test_non_http_scope_is_passed_through(self):
        app = RecordingApp()
        scope = {"type": "lifespan"}
        sent = []

        async def receive():
            return {"type": "lifespan.startup"}

        async def send(message):
            sent.append(message)

        await RequestBodyLimitMiddleware(app, 4)(scope, receive, send)

        self.assertEqual(app.calls, 1)
        self.assertIs(app.received_receive, receive)
        self.assertEqual(sent, [])


if __name__ == "__main__":
    unittest.main()
PY
nl -ba /var/tmp/ai-defense-manager-shadow/tests/test_request_body_limit.py
