# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 4: Putting the Public Key on LXC401
# Section: 4.3 Signing on VM 230 and Verifying on LXC401
# Run on: LXC401
# Script 6 of chapter 4 in this part

python3 -c 'import base64; from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey; m=base64.b64decode("ZmlyZXdhbGwtZXhlY3V0b3ItY3Jvc3MtaG9zdC10ZXN0LXYx"); s=base64.b64decode("QLo38CPI7n7jX+ugWN9oDkTwJHKuHgSPS6f/W22MHtmwBFGwWjrRS8Gga3unHNEjl/MmQAjy1KDvONC3ajSADA=="); p=Ed25519PublicKey.from_public_bytes(open("/etc/firewall-executor/authorization-ed25519.pub","rb").read()); p.verify(s,m); print("VM230_SIGNATURE: VALID")'
