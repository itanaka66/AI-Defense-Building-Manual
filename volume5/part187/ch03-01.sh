# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 187 — Chapter 3: Putting mark_active in Place So That It Always Rejects
# Run on: LXC401
# Script 1 of chapter 3 in this part

cat >> /usr/local/libexec/firewall_authorization_db.py <<'PY'


def mark_active(operation_id, request_digest, claim_id, verification_ref=None, now=None):
    """Fail closed until cryptographically verified firewall evidence is integrated."""
    raise AuthorizationRegistrationError("verified_claim_proof_required")
PY
python3 -m py_compile /usr/local/libexec/firewall_authorization_db.py
