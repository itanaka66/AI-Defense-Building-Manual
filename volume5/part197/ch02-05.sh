# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 197 — Chapter 2: Querying and Settling on VM 230
# Section: 2.2 Narrowing Exceptions and Rolling Back
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import hashlib
import os
import pathlib
import tempfile

p = pathlib.Path("app/services/firewall_claim_transport.py")
original = p.read_text()

old = '''        except Exception:
            result["unknown"] += 1
            result["failed"] += 1

    return result
'''

new = '''        except (
            FirewallClaimTransportError,
            sqlite3.Error,
            OSError,
            KeyError,
            TypeError,
            ValueError,
        ):
            result["unknown"] += 1
            result["failed"] += 1

    return result
'''

if original.count(old) != 1:
    raise SystemExit("EXCEPTION_ANCHOR_COUNT_INVALID")

source = original.replace(old, new, 1)

if "import sqlite3" not in source:
    source = source.replace("import re\\n", "import re\\nimport sqlite3\\n", 1)

old_tx = '''                confirmed = mark_claimed(
                    conn,
                    operation_id=operation_id,
                    request_digest=request_digest,
                    claim_id=claim_id,
                    claimed_at=claim["claimed_at"],
                    lease_expires_at=claim["lease_expires_at"],
                    response_json=response_json,
                    now=now,
                )
                conn.commit()

            if confirmed:
'''

new_tx = '''                try:
                    confirmed = mark_claimed(
                        conn,
                        operation_id=operation_id,
                        request_digest=request_digest,
                        claim_id=claim_id,
                        claimed_at=claim["claimed_at"],
                        lease_expires_at=claim["lease_expires_at"],
                        response_json=response_json,
                        now=now,
                    )
                    conn.commit()
                except Exception:
                    conn.rollback()
                    raise

            if confirmed:
'''

if source.count(old_tx) != 1:
    raise SystemExit("TRANSACTION_ANCHOR_COUNT_INVALID")

source = source.replace(old_tx, new_tx, 1)
ast.parse(source)

backup = p.with_name(p.name + ".pre-hardening")
if backup.exists():
    raise SystemExit("BACKUP_ALREADY_EXISTS")

backup.write_text(original)
os.chmod(backup, p.stat().st_mode & 0o777)

fd, temp_name = tempfile.mkstemp(prefix=p.name + ".", dir=str(p.parent))
try:
    with os.fdopen(fd, "w") as f:
        f.write(source)
        f.flush()
        os.fsync(f.fileno())
    ast.parse(pathlib.Path(temp_name).read_text())
    os.replace(temp_name, p)
except BaseException:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("SOURCE_UPDATED")
print("BACKUP", backup)
print("SHA256", hashlib.sha256(p.read_bytes()).hexdigest())
print("AST_PARSE_PASS")
PY
