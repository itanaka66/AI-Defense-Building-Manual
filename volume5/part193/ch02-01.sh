# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 193 — Chapter 2: Fixing the Records Module
# Section: 2.1 Idempotent Resends
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 -c '
p="/usr/local/libexec/firewall_authorization_db.py"
s=open(p).read()
old="""        if operation["status"] != "authorized":
            raise AuthorizationRegistrationError("authorization_not_claimable")
        if operation["request_digest"] != request_digest:
            raise AuthorizationRegistrationError("request_digest_mismatch")
        if operation["expires_at"] <= current:
            raise AuthorizationRegistrationError("authorization_expired")

        lease_expires_at = current + lease_seconds
        if lease_expires_at > operation["expires_at"]:
            raise AuthorizationRegistrationError("lease_exceeds_authorization")

        existing = connection.execute(
            "SELECT 1 FROM execution_claims WHERE operation_id=? OR claim_id=? LIMIT 1",
            (operation_id, claim_id),
        ).fetchone()
        if existing is not None:
            raise AuthorizationRegistrationError("execution_claim_conflict")
"""
new="""        if operation["request_digest"] != request_digest:
            raise AuthorizationRegistrationError("request_digest_mismatch")

        existing = connection.execute(
            "SELECT operation_id,claim_id,request_digest,claimed_at,lease_expires_at "
            "FROM execution_claims WHERE operation_id=? OR claim_id=? LIMIT 1",
            (operation_id, claim_id),
        ).fetchone()
        if existing is not None:
            same_claim = (
                existing["operation_id"] == operation_id
                and existing["claim_id"] == claim_id
                and existing["request_digest"] == request_digest
                and existing["lease_expires_at"] - existing["claimed_at"] == lease_seconds
            )
            if not same_claim:
                raise AuthorizationRegistrationError("execution_claim_conflict")
            if (
                operation["status"] != "authorized"
                or operation["expires_at"] <= current
                or existing["lease_expires_at"] <= current
            ):
                raise AuthorizationRegistrationError("recovery_required")
            connection.execute("COMMIT")
            return {
                "operation_id": operation_id,
                "claim_id": claim_id,
                "request_digest": request_digest,
                "claimed_at": existing["claimed_at"],
                "lease_expires_at": existing["lease_expires_at"],
            }

        if operation["status"] != "authorized":
            raise AuthorizationRegistrationError("authorization_not_claimable")
        if operation["expires_at"] <= current:
            raise AuthorizationRegistrationError("authorization_expired")

        lease_expires_at = current + lease_seconds
        if lease_expires_at > operation["expires_at"]:
            raise AuthorizationRegistrationError("lease_exceeds_authorization")
"""
assert s.count(old)==1,"exact source anchor mismatch; no write performed"
updated=s.replace(old,new)
compile(updated,p,"exec")
open(p,"w").write(updated)
print("source_updated=YES")
print("syntax_check=PASS")
'
