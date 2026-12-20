# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 193 — Chapter 3: Adding claim to the Executor
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 -c '
from pathlib import Path
p=Path("/usr/local/libexec/firewall-executor")
source=p.read_text()
anchor="    elif action == \"inspect\":\n"
assert source.count(anchor)==1, "patch_anchor_mismatch"
branch="""    elif action == "claim":
        if set(request) != {"action", "operation_id", "request_digest", "claim_id"}:
            output({"ok": False, "error": "unexpected_fields"}, 2)
        if __import__("os").geteuid() != 0:
            output({"ok": False, "error": "root_required"}, 3)

        if (
            not isinstance(request["operation_id"], str)
            or not isinstance(request["request_digest"], str)
            or not isinstance(request["claim_id"], str)
        ):
            output({"ok": False, "error": "invalid_claim_request"}, 2)

        try:
            from firewall_authorization_db import (
                claim_execution,
                AuthorizationRegistrationError,
            )
        except Exception:
            output({"ok": False, "error": "authorization_service_unavailable"}, 4)

        try:
            result = claim_execution(
                request["operation_id"],
                request["request_digest"],
                request["claim_id"],
                lease_seconds=30,
            )
        except AuthorizationRegistrationError as exc:
            error = str(exc)
            allowed = {
                "authorization_not_found",
                "authorization_not_claimable",
                "authorization_expired",
                "request_digest_mismatch",
                "lease_exceeds_authorization",
                "execution_claim_conflict",
                "recovery_required",
                "claim_schema_missing",
            }
            if error not in allowed:
                error = "claim_rejected"
            output(
                {"ok": False, "action": "claim", "error": error, "firewall_mutated": False},
                4 if error in ("recovery_required", "claim_schema_missing") else 2,
            )
        except Exception:
            output({"ok": False, "error": "claim_database_failed", "firewall_mutated": False}, 4)

        if (
            not isinstance(result, dict)
            or result.get("operation_id") != request["operation_id"]
            or result.get("claim_id") != request["claim_id"]
            or result.get("request_digest") != request["request_digest"]
            or type(result.get("claimed_at")) is not int
            or type(result.get("lease_expires_at")) is not int
            or result["lease_expires_at"] - result["claimed_at"] != 30
        ):
            output({"ok": False, "error": "claim_result_invalid", "firewall_mutated": False}, 4)

        output({
            "ok": True,
            "action": "claim",
            "operation_id": result["operation_id"],
            "claim_id": result["claim_id"],
            "request_digest": result["request_digest"],
            "claimed_at": result["claimed_at"],
            "lease_expires_at": result["lease_expires_at"],
            "claim_persisted": True,
            "firewall_mutated": False,
        })

"""
updated=source.replace(anchor,branch+anchor)
compile(updated,str(p),"exec")
p.write_text(updated)
print("source_updated=YES")
print("syntax_check=PASS")
'
