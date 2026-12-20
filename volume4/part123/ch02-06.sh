# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 123 — Chapter 2: finish and Cancellation
# Section: 2.3 confirm_execution_cancel()
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: transaction ownership and SAVEPOINT support for confirm_execution_cancel
# Changes: only the shadow's app/services/execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/execution_gateway.py \
  /var/tmp/execution_gateway.py.before_confirm_cancel_transaction_refactor

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
source = path.read_text()

start = source.index("def confirm_execution_cancel(\n")
end = source.index("\n\ndef resolve_execution_recovery(\n", start)
block = source[start:end]

old = '''    try:
        conn.execute("BEGIN IMMEDIATE")
'''
new = '''    owns_transaction = not conn.in_transaction
    savepoint = "confirm_execution_cancel_sp"

    try:
        if owns_transaction:
            conn.execute("BEGIN IMMEDIATE")
        else:
            conn.execute(f"SAVEPOINT {savepoint}")
'''
if block.count(old) != 1:
    raise SystemExit("CONFIRM_CANCEL_TRANSACTION_START_NOT_FOUND_OR_AMBIGUOUS")
block = block.replace(old, new, 1)

old = '''        _audit(conn, executor_id, "execution_cancelled_confirmed", execution_id)
        conn.commit()
'''
new = '''        _audit(conn, executor_id, "execution_cancelled_confirmed", execution_id)
        if owns_transaction:
            conn.commit()
        else:
            conn.execute(f"RELEASE SAVEPOINT {savepoint}")
'''
if block.count(old) != 1:
    raise SystemExit("CONFIRM_CANCEL_COMMIT_NOT_FOUND_OR_AMBIGUOUS")
block = block.replace(old, new, 1)

old = '''    except (ExecutionIntegrityError, ExecutionConflictError, ValueError):
        conn.rollback()
        raise
    except Exception:
        conn.rollback()
        raise
'''
new = '''    except (ExecutionIntegrityError, ExecutionConflictError, ValueError):
        if owns_transaction:
            conn.rollback()
        else:
            conn.execute(f"ROLLBACK TO SAVEPOINT {savepoint}")
            conn.execute(f"RELEASE SAVEPOINT {savepoint}")
        raise
    except Exception:
        if owns_transaction:
            conn.rollback()
        else:
            conn.execute(f"ROLLBACK TO SAVEPOINT {savepoint}")
            conn.execute(f"RELEASE SAVEPOINT {savepoint}")
        raise
'''
if block.count(old) != 1:
    raise SystemExit("CONFIRM_CANCEL_EXCEPTION_HANDLERS_NOT_FOUND_OR_AMBIGUOUS")
block = block.replace(old, new, 1)

path.write_text(source[:start] + block + source[end:])
print("CONFIRM_CANCEL_TRANSACTION_REFACTOR_APPLIED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionGateway.test_confirm_cancel_preserves_caller_transaction_on_success \
  tests.test_execution_gateway.TestExecutionGateway.test_confirm_cancel_failure_preserves_caller_transaction_and_rolls_back_own_changes \
  -v
