# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 124 — Chapter 1: Execution Verification Records
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix transaction ownership in record_execution_verification()
# Changes: only the shadow's app/services/execution_verification_service.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/execution_verification_service.py \
  /var/tmp/execution_verification_service.py.before_transaction_refactor

python3 - <<'PY'
from pathlib import Path

path = Path("app/services/execution_verification_service.py")
source = path.read_text()

old = '''    try:
        conn.execute("BEGIN IMMEDIATE")

        row = conn.execute(
'''

new = '''    owns_transaction = not conn.in_transaction
    savepoint_name = "record_execution_verification_sp"
    savepoint_created = False

    def rollback_owned_scope() -> None:
        nonlocal savepoint_created

        if owns_transaction:
            if conn.in_transaction:
                conn.rollback()
        elif savepoint_created:
            conn.execute(f"ROLLBACK TO SAVEPOINT {savepoint_name}")
            conn.execute(f"RELEASE SAVEPOINT {savepoint_name}")
            savepoint_created = False

    try:
        if owns_transaction:
            conn.execute("BEGIN IMMEDIATE")
        else:
            conn.execute(f"SAVEPOINT {savepoint_name}")
            savepoint_created = True

        row = conn.execute(
'''

if source.count(old) != 1:
    raise SystemExit("Transaction start anchor mismatch; no changes made")
source = source.replace(old, new, 1)

old_commit = '''        conn.commit()

        return {
'''
new_commit = '''        if owns_transaction:
            conn.commit()
        else:
            conn.execute(f"RELEASE SAVEPOINT {savepoint_name}")
            savepoint_created = False

        return {
'''
if source.count(old_commit) != 1:
    raise SystemExit("Commit anchor mismatch; no changes made")
source = source.replace(old_commit, new_commit, 1)

old_handlers = '''    except (
        ExecutionIntegrityError,
        ExecutionConflictError,
        ValueError,
    ):
        conn.rollback()
        raise
    except sqlite3.IntegrityError as exc:
        conn.rollback()
        raise ExecutionConflictError(
            "Verification record conflicts with database constraints"
        ) from exc
    except Exception:
        conn.rollback()
        raise
'''
new_handlers = '''    except (
        ExecutionIntegrityError,
        ExecutionConflictError,
        ValueError,
    ):
        rollback_owned_scope()
        raise
    except sqlite3.IntegrityError as exc:
        rollback_owned_scope()
        raise ExecutionConflictError(
            "Verification record conflicts with database constraints"
        ) from exc
    except Exception:
        rollback_owned_scope()
        raise
'''
if source.count(old_handlers) != 1:
    raise SystemExit("Exception handler anchor mismatch; no changes made")
source = source.replace(old_handlers, new_handlers, 1)

path.write_text(source)
print("VERIFICATION_TRANSACTION_REFACTOR_APPLIED")
PY

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_verification_service -v
