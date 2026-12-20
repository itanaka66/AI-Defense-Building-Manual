# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 107 — Chapter 2: The DB Wrappers
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/execution_gateway.py
# Purpose: match the executor principal at cancellation request via the DB
# Changes: shadow source only. DB and production environment are not changed

set -e
cd /var/tmp/ai-defense-manager-shadow

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
text = path.read_text()

old = '''def request_execution_cancel_from_database(
    execution_id: str, executor_id: str
) -> dict:
    """Request cancellation using the application's configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return request_execution_cancel(conn, execution_id, executor_id)
'''

new = '''def request_execution_cancel_from_database(
    execution_id: str,
    executor_id: str,
    executor_principal_id: str | None = None,
) -> dict:
    """Request cancellation using the application's configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return request_execution_cancel(
            conn,
            execution_id,
            executor_id,
            executor_principal_id=executor_principal_id,
        )
'''

if text.count(old) != 1:
    raise SystemExit("CANCEL_REQUEST_DATABASE_WRAPPER_NOT_UNIQUE")

path.write_text(text.replace(old, new, 1))
print("CANCEL_REQUEST_DATABASE_WRAPPER_PRINCIPAL_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/execution_gateway.py
