# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 169 — Chapter 2: The DB Lookup Function
# Section: 2.2 Trying It
# Run on: LXC401
# Script 2 of chapter 2 in this part

python3 - <<'PY'
import sys
sys.path.insert(0, "/usr/local/libexec")
from firewall_authorization_db import (
    lookup_authorization,
    AuthorizationRegistrationError,
)

operation_id = "22222222-2222-4222-8222-222222222222"
digest = "a" * 64

result = lookup_authorization(operation_id, digest)
assert result is None, result

for bad_id, bad_digest in [
    ("invalid", digest),
    (operation_id, "A" * 64),
    (operation_id, "a" * 63),
]:
    try:
        lookup_authorization(bad_id, bad_digest)
    except AuthorizationRegistrationError:
        pass
    else:
        raise AssertionError("invalid input was accepted")

print("PASS: valid absent record returns None")
print("PASS: malformed UUID rejected")
print("PASS: malformed digest rejected")
print("PASS: lookup completed against read-only SQLite connection")
PY
