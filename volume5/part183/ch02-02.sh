# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 183 — Chapter 2: Confirming That the Keys Are a Pair
# Run on: LXC401
# Script 2 of chapter 2 in this part

python3 -c '
import hashlib
path = "/etc/firewall-executor/authorization-ed25519.pub"
with open(path, "rb") as f:
    key = f.read()
print("public_key_length={}".format(len(key)))
print("public_key_sha256={}".format(hashlib.sha256(key).hexdigest()))
'
