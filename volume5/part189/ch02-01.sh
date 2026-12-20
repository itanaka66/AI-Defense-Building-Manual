# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 189 — Chapter 2: Looking at the Right's Expiry
# Section: 2.1 Trying the Classification
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 -c '
import time
now = int(time.time())

def classify(record, current):
    authorization = (
        "active"
        if record["status"] == "authorized" and record["expires_at"] > current
        else "expired"
        if record["status"] == "expired" or record["expires_at"] <= current
        else "invalid"
    )
    claim = record["claim"]
    if claim is None:
        claim_state = "unclaimed"
    elif (
        type(claim.get("claimed_at")) is not int
        or type(claim.get("lease_expires_at")) is not int
        or claim["claimed_at"] > current
        or claim["lease_expires_at"] <= claim["claimed_at"]
    ):
        claim_state = "invalid"
    elif claim["lease_expires_at"] <= current:
        claim_state = "expired"
    else:
        claim_state = "active"
    return authorization, claim_state

cases = [
    ("authorization_expired", {"status":"expired","expires_at":now+100,"claim":None}, ("expired","unclaimed")),
    ("no_claim", {"status":"authorized","expires_at":now+100,"claim":None}, ("active","unclaimed")),
    ("active_claim", {"status":"authorized","expires_at":now+100,"claim":{"claimed_at":now-10,"lease_expires_at":now+20}}, ("active","active")),
    ("expired_claim", {"status":"authorized","expires_at":now+100,"claim":{"claimed_at":now-60,"lease_expires_at":now-30}}, ("active","expired")),
]
for name, record, expected in cases:
    actual = classify(record, now)
    assert actual == expected, (name, actual, expected)
    print(name + "=PASS")
print("production_db_touched=NO")
print("firewall_mutated=NO")
print("source_changed=NO")
'
