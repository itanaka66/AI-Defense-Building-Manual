# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 183 — Chapter 2: Confirming That the Keys Are a Pair
# Run on: VM 230
# Script 1 of chapter 2 in this part

python3 -c '
import os, stat, hashlib
from cryptography.hazmat.primitives import serialization
path = "/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem"
s = os.stat(path)
with open(path, "rb") as f:
    key = serialization.load_pem_private_key(f.read(), password=None)
pub = key.public_key().public_bytes(
    encoding=serialization.Encoding.Raw,
    format=serialization.PublicFormat.Raw
)
print("key_file_mode={}".format(stat.filemode(s.st_mode)))
print("key_file_uid={} gid={}".format(s.st_uid, s.st_gid))
print("key_type={}".format(type(key).__name__))
print("public_key_sha256={}".format(hashlib.sha256(pub).hexdigest()))
'
