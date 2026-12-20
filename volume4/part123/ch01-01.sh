# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 123 — Chapter 1: claim and start
# Section: 1.1 claim_execution()
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: transaction ownership and SAVEPOINT support for claim_execution
# Changes: only the shadow's app/services/execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/execution_gateway.py \
  /var/tmp/execution_gateway.py.before_claim_transaction_refactor

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/execution_gateway.py")
source = path.read_text()

start = source.index("def claim_execution(\n")
end = source.index("\n\ndef start_execution(\n", start)
block = source[start:end]

old = '''    try:
        conn.execute("BEGIN IMMEDIATE")
'''
new = '''    owns_transaction = not conn.in_transaction
    savepoint = "claim_execution_sp"

    try:
        if owns_transaction:
            conn.execute("BEGIN IMMEDIATE")
        else:
            conn.execute(f"SAVEPOINT {savepoint}")
'''
if block.count(old) != 1:
    raise SystemExit("CLAIM_TRANSACTION_START_NOT_FOUND_OR_AMBIGUOUS")
block = block.replace(old, new, 1)

old = '''        _audit(conn, executor_id, "execution_claimed", execution_id)
        conn.commit()
'''
new = '''        _audit(conn, executor_id, "execution_claimed", execution_id)
        if owns_transaction:
            conn.commit()
        else:
            conn.execute(f"RELEASE SAVEPOINT {savepoint}")
'''
if block.count(old) != 1:
    raise SystemExit("CLAIM_TRANSACTION_COMMIT_NOT_FOUND_OR_AMBIGUOUS")
block = block.replace(old, new, 1)

old = '''    except (ProposalNotApprovedError, ExecutionConflictError,
            ExecutionIntegrityError, ValueError):
        conn.rollback()
        raise
    except sqlite3.IntegrityError as exc:
        conn.rollback()
        raise ExecutionConflictError("Execution claim conflicts with existing state") from exc
    except Exception:
        conn.rollback()
        raise
'''
new = '''    except (ProposalNotApprovedError, ExecutionConflictError,
            ExecutionIntegrityError, ValueError):
        if owns_transaction:
            conn.rollback()
        else:
            conn.execute(f"ROLLBACK TO SAVEPOINT {savepoint}")
            conn.execute(f"RELEASE SAVEPOINT {savepoint}")
        raise
    except sqlite3.IntegrityError as exc:
        if owns_transaction:
            conn.rollback()
        else:
            conn.execute(f"ROLLBACK TO SAVEPOINT {savepoint}")
            conn.execute(f"RELEASE SAVEPOINT {savepoint}")
        raise ExecutionConflictError("Execution claim conflicts with existing state") from exc
    except Exception:
        if owns_transaction:
            conn.rollback()
        else:
            conn.execute(f"ROLLBACK TO SAVEPOINT {savepoint}")
            conn.execute(f"RELEASE SAVEPOINT {savepoint}")
        raise
'''
if block.count(old) != 1:
    raise SystemExit("CLAIM_EXCEPTION_HANDLERS_NOT_FOUND_OR_AMBIGUOUS")
block = block.replace(old, new, 1)

path.write_text(source[:start] + block + source[end:])
print("CLAIM_TRANSACTION_REFACTOR_APPLIED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway.TestExecutionGateway.test_claim_preserves_caller_transaction_on_success \
  tests.test_execution_gateway.TestExecutionGateway.test_claim_failure_preserves_caller_transaction_and_rolls_back_own_changes \
  -v
