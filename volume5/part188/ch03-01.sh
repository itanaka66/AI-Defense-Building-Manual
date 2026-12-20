# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 188 — Chapter 3: Looking Up the Right to Execute
# Section: 3.1 Adding the Function
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 -c '
from pathlib import Path
import shutil
import py_compile

p = Path("/usr/local/libexec/firewall_authorization_db.py")
backup = Path(str(p) + ".pre-claim-lookup")
source = p.read_text()

if "def lookup_execution_claim(" in source:
    raise SystemExit("ABORT: function_already_exists")
if backup.exists():
    raise SystemExit("ABORT: backup_already_exists")

lines = [
    "",
    "",
    "def lookup_execution_claim(operation_id, request_digest):",
    "    \"\"\"Read authorization and exclusive claim without database writes.\"\"\"",
    "    if os.geteuid() != 0:",
    "        raise AuthorizationRegistrationError(\"root_required\")",
    "    if not isinstance(operation_id, str):",
    "        raise AuthorizationRegistrationError(\"invalid_operation_id\")",
    "    try:",
    "        parsed_id = uuid.UUID(operation_id)",
    "    except (ValueError, AttributeError, TypeError):",
    "        raise AuthorizationRegistrationError(\"invalid_operation_id\")",
    "    if str(parsed_id) != operation_id:",
    "        raise AuthorizationRegistrationError(\"invalid_operation_id\")",
    "    if not isinstance(request_digest, str) or re.fullmatch(r\"[0-9a-f]{64}\", request_digest) is None:",
    "        raise AuthorizationRegistrationError(\"invalid_request_digest\")",
    "    connection = sqlite3.connect(f\"file:{DB_PATH}?mode=ro\", uri=True, timeout=5, isolation_level=None)",
    "    try:",
    "        connection.row_factory = sqlite3.Row",
    "        connection.execute(\"PRAGMA query_only=ON\")",
    "        connection.execute(\"PRAGMA busy_timeout=5000\")",
    "        table = connection.execute(",
    "            \"SELECT 1 FROM sqlite_master WHERE type=? AND name=?\",",
    "            (\"table\", \"execution_claims\"),",
    "        ).fetchone()",
    "        if table is None:",
    "            raise AuthorizationRegistrationError(\"claim_schema_missing\")",
    "        row = connection.execute(",
    "            \"SELECT o.operation_id, o.ip, o.status, o.expires_at, o.request_digest, \"",
    "            \"c.claim_id, c.request_digest AS claim_digest, c.claimed_at, c.lease_expires_at \"",
    "            \"FROM operations AS o LEFT JOIN execution_claims AS c \"",
    "            \"ON c.operation_id=o.operation_id WHERE o.operation_id=?\",",
    "            (operation_id,),",
    "        ).fetchone()",
    "        if row is None or row[\"request_digest\"] != request_digest:",
    "            return None",
    "        claim = None",
    "        if row[\"claim_id\"] is not None:",
    "            if row[\"claim_digest\"] != request_digest:",
    "                raise AuthorizationRegistrationError(\"claim_digest_mismatch\")",
    "            claim = {",
    "                \"claim_id\": row[\"claim_id\"],",
    "                \"claimed_at\": row[\"claimed_at\"],",
    "                \"lease_expires_at\": row[\"lease_expires_at\"],",
    "            }",
    "        return {",
    "            \"operation_id\": row[\"operation_id\"],",
    "            \"ip\": row[\"ip\"],",
    "            \"status\": row[\"status\"],",
    "            \"expires_at\": row[\"expires_at\"],",
    "            \"request_digest\": row[\"request_digest\"],",
    "            \"claim\": claim,",
    "        }",
    "    except sqlite3.OperationalError as exc:",
    "        if \"no such table\" in str(exc).lower():",
    "            raise AuthorizationRegistrationError(\"claim_schema_missing\") from exc",
    "        raise",
    "    finally:",
    "        connection.close()",
]
addition = "\n".join(lines)
updated = source.rstrip() + addition + "\n"
compile(updated, str(p), "exec")
shutil.copy2(p, backup)
p.write_text(updated)
py_compile.compile(str(p), doraise=True)
print("backup_created=PASS")
print("lookup_execution_claim=ADDED")
print("python_syntax=PASS")
'
