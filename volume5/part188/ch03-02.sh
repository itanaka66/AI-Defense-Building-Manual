# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 188 — Chapter 3: Looking Up the Right to Execute
# Section: 3.2 Confirming That It Stops on the Production DB
# Run on: LXC401
# Script 2 of chapter 3 in this part

python3 -c '
import sys
sys.path.insert(0, "/usr/local/libexec")
from firewall_authorization_db import lookup_execution_claim, AuthorizationRegistrationError
try:
    lookup_execution_claim("00000000-0000-4000-8000-000000000001", "a" * 64)
except AuthorizationRegistrationError as exc:
    assert str(exc) == "claim_schema_missing", str(exc)
    print("missing_claim_schema_fail_closed=PASS")
    print("error_code=" + str(exc))
else:
    raise SystemExit("FAIL: expected claim_schema_missing")
'
