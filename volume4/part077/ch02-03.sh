# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 2: Checking the Approval API in Isolation
# Section: 2.2 Starting and Checking in Isolation
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

umask 077

/opt/ai-defense-manager/venv/bin/python3 - <<'PY'
import json
import os
import shutil
import socket
import sqlite3
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from pathlib import Path
from uuid import uuid4

ROOT = Path("/opt/ai-defense-manager")
PYTHON = str(ROOT / "venv/bin/python")
PORT = 18000
BASE = f"http://127.0.0.1:{PORT}"

os.umask(0o077)
sys.path.insert(0, str(ROOT))

temp_dir = Path(tempfile.mkdtemp(prefix="aidm-approval-isolated-"))
os.chmod(temp_dir, 0o700)

db_path = temp_dir / "isolated-test.db"
launcher = temp_dir / "isolated_server.py"
server_log = temp_dir / "server.log"

server = None
log_stream = None
exit_code = 0

try:
    # Ensure the approved isolated port is available.
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
        sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        sock.bind(("127.0.0.1", PORT))

    # Redirect application DB references before importing dependent modules.
    import app.services.analysis_history as history
    history.DB_PATH = db_path

    import app.services.api_tokens as tokens
    tokens.DB_PATH = db_path

    history.initialize_database()
    tokens.initialize_api_token_store()

    approval_token_id, approval_token = tokens.issue_token(
        "isolated-approval-test",
        {"approve"},
        1,
    )
    read_token_id, read_token = tokens.issue_token(
        "isolated-read-test",
        {"read"},
        1,
    )

    # Seed only the isolated database with two pending proposals.
    proposal_approve = str(uuid4())
    proposal_reject = str(uuid4())
    run_approve = str(uuid4())
    run_reject = str(uuid4())

    with sqlite3.connect(db_path) as conn:
        conn.execute("PRAGMA foreign_keys=ON")

        for run_id in (run_approve, run_reject):
            conn.execute(
                """
                INSERT INTO analysis_runs (
                    run_id, request_id, created_at, severity, confidence,
                    summary, recommended_action, reasoning, evidence_count,
                    status
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    run_id, str(uuid4()), "2026-11-27T00:00:00+00:00",
                    "high", 0.95, "isolated test", "temporary_block_ip",
                    "isolated verification only", 2, "completed",
                ),
            )

        for proposal_id, run_id in (
            (proposal_approve, run_approve),
            (proposal_reject, run_reject),
        ):
            conn.execute(
                """
                INSERT INTO action_proposals (
                    proposal_id, run_id, action_type, target_ip,
                    ttl_seconds, requires_human_approval, status, created_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    proposal_id, run_id, "temporary_block_ip",
                    "192.0.2.10", 60, 1, "pending",
                    "2026-11-27T00:00:00+00:00",
                ),
            )
            conn.execute(
                """
                INSERT INTO action_approvals (
                    approval_id, proposal_id, decision
                ) VALUES (?, ?, ?)
                """,
                (str(uuid4()), proposal_id, "pending"),
            )

    # This child process patches DB_PATH before importing app.main.
    launcher.write_text(
        """
import sys
from pathlib import Path

sys.path.insert(0, "/opt/ai-defense-manager")

import app.services.analysis_history as history
history.DB_PATH = Path(sys.argv[1])

import app.services.api_tokens as tokens
tokens.DB_PATH = history.DB_PATH

import uvicorn
from app.main import app

uvicorn.run(
    app,
    host="127.0.0.1",
    port=18000,
    log_level="warning",
    access_log=False,
)
""".strip() + "\n",
        encoding="utf-8",
    )
    os.chmod(launcher, 0o600)

    log_stream = open(server_log, "w", encoding="utf-8")
    server = subprocess.Popen(
        [PYTHON, str(launcher), str(db_path)],
        cwd=str(ROOT),
        stdin=subprocess.DEVNULL,
        stdout=log_stream,
        stderr=subprocess.STDOUT,
        close_fds=True,
        start_new_session=True,
    )

    def request(method, path, token=None):
        headers = {}
        if token is not None:
            headers["Authorization"] = f"Bearer {token}"

        req = urllib.request.Request(
            BASE + path,
            method=method,
            headers=headers,
        )
        try:
            with urllib.request.urlopen(req, timeout=4) as response:
                return response.status, response.read()
        except urllib.error.HTTPError as exc:
            return exc.code, exc.read()

    # Wait for isolated application startup.
    ready = False
    for _ in range(80):
        if server.poll() is not None:
            break
        try:
            status, _ = request("GET", "/health")
            if status == 200:
                ready = True
                break
        except Exception:
            time.sleep(0.1)

    if not ready:
        raise RuntimeError("Isolated Uvicorn did not become ready")

    print("ISOLATED_SERVER=READY")
    print("ISOLATED_PORT=18000")
    print("PRODUCTION_PORT=8000_UNTOUCHED")
    print("PRODUCTION_DATABASE=UNTOUCHED")

    tests = []

    # Unauthenticated request must be rejected.
    status, _ = request(
        "POST",
        f"/api/v1/approvals/{proposal_approve}/approve",
    )
    tests.append(("unauthenticated_401", status == 401, status))

    # Read-only token must not authorize approval.
    status, _ = request(
        "POST",
        f"/api/v1/approvals/{proposal_approve}/approve",
        read_token,
    )
    tests.append(("read_scope_denied_403", status == 403, status))

    # Approve using isolated approve-only token.
    status, body = request(
        "POST",
        f"/api/v1/approvals/{proposal_approve}/approve",
        approval_token,
    )
    response = json.loads(body) if body else {}
    tests.append((
        "approval_success_200",
        status == 200 and response.get("decision") == "approved",
        status,
    ))

    # A second decision for the same proposal must conflict.
    status, _ = request(
        "POST",
        f"/api/v1/approvals/{proposal_approve}/reject",
        approval_token,
    )
    tests.append(("duplicate_decision_409", status == 409, status))

    # Reject the second isolated proposal.
    status, body = request(
        "POST",
        f"/api/v1/approvals/{proposal_reject}/reject",
        approval_token,
    )
    response = json.loads(body) if body else {}
    tests.append((
        "rejection_success_200",
        status == 200 and response.get("decision") == "rejected",
        status,
    ))

    # Unknown proposal must return 404.
    status, _ = request(
        "POST",
        f"/api/v1/approvals/{uuid4()}/approve",
        approval_token,
    )
    tests.append(("unknown_proposal_404", status == 404, status))

    print("===== ISOLATED API TEST RESULTS =====")
    for name, passed, status in tests:
        print(f"{name}={'PASS' if passed else 'FAIL'} HTTP={status}")

    passed_count = sum(1 for _, passed, _ in tests if passed)
    print(f"TESTS_PASSED={passed_count}/{len(tests)}")

    if passed_count != len(tests):
        exit_code = 1

except Exception as exc:
    print("ISOLATED_TEST_ERROR=", type(exc).__name__)
    exit_code = 1

finally:
    # Stop only the exact isolated process started by this script.
    if server is not None:
        if server.poll() is None:
            server.terminate()
            try:
                server.wait(timeout=5)
            except subprocess.TimeoutExpired:
                server.kill()
                server.wait(timeout=5)

        print("ISOLATED_SERVER_STOPPED=", server.poll() is not None)

    if log_stream is not None:
        log_stream.close()

    # Remove only the temporary directory created by this run.
    shutil.rmtree(temp_dir)
    print("ISOLATED_TEMP_DATA_REMOVED=YES")

print("PRODUCTION_SERVICE_RESTARTED=NO")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_USED=NO")
print("DEFENSIVE_ACTION_EXECUTED=NO")
print("ISOLATED_VERIFICATION_EXIT=", exit_code)

sys.exit(exit_code)
PY
