# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 183 — Chapter 3: Rejecting Non-Canonical Base64
# Section: 3.1 Confirming the Problem
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 -c '
import base64
alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
raw = bytes(range(64))
canonical = base64.b64encode(raw).decode("ascii")
pos = len(canonical) - 3
for ch in alphabet:
    if ch == canonical[pos]:
        continue
    candidate = canonical[:pos] + ch + canonical[pos + 1:]
    try:
        decoded = base64.b64decode(candidate, validate=True)
    except Exception:
        continue
    if decoded == raw:
        print("canonical_accepted=True")
        print("noncanonical_accepted_by_validate=True")
        print("same_decoded_bytes=True")
        break
else:
    print("noncanonical_accepted_by_validate=False")
'
