# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 55 — Chapter 4: Adding the Limits
# Section: 4.2 Applying the Patch
# Run on: VM 230
# Script 3 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: APPLY DOS PROTECTION PATCH ====="

BACKUP_DIR="/var/backups/ai-defense-manager/dos-protection-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR/systemd"

cp -a app/main.py app/services/ai_analysis.py "$BACKUP_DIR/"
cp -a /etc/systemd/system/ai-defense-manager.service "$BACKUP_DIR/systemd/"
cp -a /etc/systemd/system/ai-defense-manager.service.d/20-sqlite.conf "$BACKUP_DIR/systemd/"

sha256sum \
  "$BACKUP_DIR/main.py" \
  "$BACKUP_DIR/ai_analysis.py" \
  "$BACKUP_DIR/systemd/ai-defense-manager.service" \
  "$BACKUP_DIR/systemd/20-sqlite.conf" \
  > "$BACKUP_DIR/SHA256SUMS"

echo "BACKUP_DIR=$BACKUP_DIR"
echo "BACKUP_VERIFICATION:"
sha256sum -c "$BACKUP_DIR/SHA256SUMS"

echo
echo "--- Apply application patches ---"

./venv/bin/python - <<'PY'
from pathlib import Path

main_path = Path("app/main.py")
analysis_path = Path("app/services/ai_analysis.py")

main = main_path.read_text()
analysis = analysis_path.read_text()

old_import = "from fastapi import FastAPI\n"
new_import = """from fastapi import FastAPI


class RequestBodyLimitMiddleware:
    def __init__(self, app, max_body_bytes: int = 256 * 1024):
        self.app = app
        self.max_body_bytes = max_body_bytes

    async def __call__(self, scope, receive, send):
        if scope.get("type") != "http":
            await self.app(scope, receive, send)
            return

        headers = dict(scope.get("headers", []))
        content_length = headers.get(b"content-length")

        if content_length is not None:
            try:
                declared_length = int(content_length)
            except ValueError:
                declared_length = None

            if declared_length is not None and declared_length > self.max_body_bytes:
                await self._reject(send)
                return

        body = bytearray()

        while True:
            message = await receive()

            if message["type"] == "http.disconnect":
                return

            if message["type"] != "http.request":
                continue

            chunk = message.get("body", b"")

            if len(body) + len(chunk) > self.max_body_bytes:
                await self._reject(send)
                return

            body.extend(chunk)

            if not message.get("more_body", False):
                break

        body_bytes = bytes(body)
        replayed = False

        async def replay_receive():
            nonlocal replayed
            if not replayed:
                replayed = True
                return {
                    "type": "http.request",
                    "body": body_bytes,
                    "more_body": False,
                }
            return await receive()

        await self.app(scope, replay_receive, send)

    async def _reject(self, send):
        body = b'{"detail":"Request body exceeds 256 KiB limit"}'
        await send({
            "type": "http.response.start",
            "status": 413,
            "headers": [
                (b"content-type", b"application/json"),
                (b"content-length", str(len(body)).encode("ascii")),
            ],
        })
        await send({
            "type": "http.response.body",
            "body": body,
        })
"""

if main.count(old_import) != 1:
    raise RuntimeError("Unexpected FastAPI import block; no main.py changes made")

main = main.replace(old_import, new_import, 1)

app_marker = """    lifespan=lifespan,
)

app.include_router(analysis_router)
"""
app_replacement = """    lifespan=lifespan,
)

app.add_middleware(
    RequestBodyLimitMiddleware,
    max_body_bytes=256 * 1024,
)

app.include_router(analysis_router)
"""

if main.count(app_marker) != 1:
    raise RuntimeError("Unexpected FastAPI app construction; no main.py changes made")

main = main.replace(app_marker, app_replacement, 1)

if "RequestBodyLimitMiddleware" in analysis:
    raise RuntimeError("Unexpected existing analysis semaphore patch")

analysis = analysis.replace(
    "import json\n",
    "import asyncio\nimport json\n",
    1,
)

analysis = analysis.replace(
    'MODEL_NAME = "qwen3:8b"\n',
    'MODEL_NAME = "qwen3:8b"\n\n_ANALYSIS_SEMAPHORE = asyncio.Semaphore(1)\n',
    1,
)

function_marker = "async def analyze_events(\n"
if analysis.count(function_marker) != 1:
    raise RuntimeError("Unexpected analyze_events declaration")

analysis = analysis.replace(
    function_marker,
    "async def _analyze_events_unlimited(\n",
    1,
)

analysis += """


async def analyze_events(
    request: AIAnalysisRequest,
) -> AIAnalysisProposal:
    # Serialize Ollama inference; excess analysis requests wait here.
    async with _ANALYSIS_SEMAPHORE:
        return await _analyze_events_unlimited(request)
"""

main_path.write_text(main)
analysis_path.write_text(analysis)

print("MAIN_BODY_LIMIT_PATCH=APPLIED")
print("ANALYSIS_SEMAPHORE_PATCH=APPLIED")
PY

PATCH_STATUS=$?

if [ "$PATCH_STATUS" -ne 0 ]; then
  echo "APPLICATION_PATCH=FAILED"
else
  echo
  echo "--- Install Uvicorn systemd drop-in ---"

  cat > /etc/systemd/system/ai-defense-manager.service.d/30-dos-protection.conf <<'EOF'
[Service]
ExecStart=
ExecStart=/opt/ai-defense-manager/venv/bin/uvicorn app.main:app --host 127.0.0.1 --port 8000 --limit-concurrency 8 --backlog 32 --timeout-keep-alive 5
EOF

  chmod 644 /etc/systemd/system/ai-defense-manager.service.d/30-dos-protection.conf

  echo
  echo "--- Python syntax validation ---"
  ./venv/bin/python -m py_compile app/main.py app/services/ai_analysis.py
  echo "PYTHON_SYNTAX_EXIT=$?"

  echo
  echo "--- Ownership and permissions ---"
  stat -c '%n owner=%U group=%G mode=%a size=%s' \
    app/main.py \
    app/services/ai_analysis.py \
    /etc/systemd/system/ai-defense-manager.service.d/30-dos-protection.conf

  echo
  echo "--- New source hashes ---"
  sha256sum app/main.py app/services/ai_analysis.py \
    /etc/systemd/system/ai-defense-manager.service.d/30-dos-protection.conf

  echo
  echo "--- systemd configuration verification ---"
  systemd-analyze verify ai-defense-manager.service
  echo "SYSTEMD_VERIFY_EXIT=$?"

  echo
  echo "--- Effective ExecStart ---"
  systemctl show ai-defense-manager.service -p ExecStart

  echo
  echo "--- Existing service state (not restarted) ---"
  systemctl is-active ai-defense-manager.service
fi

echo
echo "BACKUP_DIR=$BACKUP_DIR"
echo "SERVICE_RESTARTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "WAZUH_REQUESTED=NO"
echo "DATABASE_TEST_WRITES=NO"
