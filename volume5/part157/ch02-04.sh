# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 157 — Chapter 2: The Recording Module
# Section: 2.3 Separating the Errors
# Run on: LXC401
# Script 4 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path
p = Path("/usr/local/libexec/firewall_authorization_db.py")
s = p.read_text()
old = '''    except sqlite3.IntegrityError as exc:
        if connection.in_transaction:
            connection.execute("ROLLBACK")
        raise AuthorizationRegistrationError(
            "duplicate_or_conflicting_authorization"
        ) from exc
'''
new = '''    except sqlite3.IntegrityError as exc:
        if connection.in_transaction:
            connection.execute("ROLLBACK")
        if exc.sqlite_errorcode in (
            sqlite3.SQLITE_CONSTRAINT_UNIQUE,
            sqlite3.SQLITE_CONSTRAINT_PRIMARYKEY,
        ):
            raise AuthorizationRegistrationError(
                "duplicate_or_conflicting_authorization"
            ) from exc
        raise AuthorizationRegistrationError(
            "database_integrity_error"
        ) from exc
'''
if s.count(old) != 1:
    raise SystemExit("EXPECTED_EXCEPTION_BLOCK_NOT_FOUND")
p.write_text(s.replace(old, new))
print("EXCEPTION_HANDLING_UPDATED")
PY
