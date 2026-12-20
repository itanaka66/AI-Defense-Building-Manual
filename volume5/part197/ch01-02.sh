# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 197 — Chapter 1: Adding claim_lookup to the Executor
# Section: 1.2 Adding the Process
# Run on: LXC401
# Script 2 of chapter 1 in this part

python3 -c '
from pathlib import Path
import ast
p = Path("/usr/local/libexec/firewall-executor")
s = p.read_text()
needle = "    elif action == \"inspect\":\n"
assert s.count(needle) == 1, "inspect insertion point must occur exactly once"
block = [
"    elif action == \"claim_lookup\":",
"        if set(request) != {\"action\", \"operation_id\", \"request_digest\"}:",
"            output({\"ok\": False, \"error\": \"unexpected_fields\"}, 2)",
"        if __import__(\"os\").geteuid() != 0:",
"            output({\"ok\": False, \"error\": \"root_required\"}, 3)",
"        if not isinstance(request[\"operation_id\"], str) or not isinstance(request[\"request_digest\"], str):",
"            output({\"ok\": False, \"error\": \"invalid_claim_lookup_request\"}, 2)",
"        try:",
"            from firewall_authorization_db import lookup_execution_claim, AuthorizationRegistrationError",
"        except Exception:",
"            output({\"ok\": False, \"error\": \"authorization_service_unavailable\"}, 4)",
"        try:",
"            record = lookup_execution_claim(request[\"operation_id\"], request[\"request_digest\"])",
"        except AuthorizationRegistrationError as exc:",
"            code = str(exc)",
"            allowed = {\"root_required\", \"invalid_operation_id\", \"invalid_request_digest\", \"claim_schema_missing\", \"claim_digest_mismatch\"}",
"            if code not in allowed:",
"                code = \"claim_lookup_rejected\"",
"            output({\"ok\": False, \"action\": \"claim_lookup\", \"error\": code, \"database_mutated\": False, \"firewall_mutated\": False}, 4 if code in (\"claim_schema_missing\", \"claim_digest_mismatch\") else 2)",
"        except Exception:",
"            output({\"ok\": False, \"error\": \"claim_lookup_database_failed\", \"database_mutated\": False, \"firewall_mutated\": False}, 4)",
"        if record is None:",
"            output({\"ok\": False, \"action\": \"claim_lookup\", \"error\": \"not_found\", \"found\": False, \"database_mutated\": False, \"firewall_mutated\": False})",
"        claim = record.get(\"claim\")",
"        if (not isinstance(record, dict) or record.get(\"operation_id\") != request[\"operation_id\"] or record.get(\"request_digest\") != request[\"request_digest\"] or not isinstance(record.get(\"ip\"), str) or type(record.get(\"expires_at\")) is not int or not isinstance(record.get(\"status\"), str)):",
"            output({\"ok\": False, \"error\": \"claim_lookup_result_invalid\", \"database_mutated\": False, \"firewall_mutated\": False}, 4)",
"        if claim is not None and (not isinstance(claim, dict) or not isinstance(claim.get(\"claim_id\"), str) or type(claim.get(\"claimed_at\")) is not int or type(claim.get(\"lease_expires_at\")) is not int or claim[\"lease_expires_at\"] <= claim[\"claimed_at\"]):",
"            output({\"ok\": False, \"error\": \"claim_lookup_result_invalid\", \"database_mutated\": False, \"firewall_mutated\": False}, 4)",
"        output({\"ok\": True, \"action\": \"claim_lookup\", \"found\": claim is not None, \"operation_id\": record[\"operation_id\"], \"request_digest\": record[\"request_digest\"], \"claim\": claim, \"database_mutated\": False, \"firewall_mutated\": False})",
"",
]
block_text = "\n".join(block) + "\n"
candidate = s.replace(needle, block_text + needle)
ast.parse(candidate)
tmp = p.with_suffix(".tmp")
tmp.write_text(candidate)
ast.parse(tmp.read_text())
tmp.chmod(p.stat().st_mode)
tmp.replace(p)
print("SOURCE_UPDATED")
print("backup:", Path(str(p) + ".pre-claim-lookup-20261216").exists())
print("bytes:", p.stat().st_size)
'
