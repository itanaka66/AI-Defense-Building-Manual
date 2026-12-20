# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 3: Creating the Signing Key
# Section: 3.1 Creating the Private Key on VM 230
# Run on: VM 230
# Script 2 of chapter 3 in this part

python3 -c 'import os; from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey; from cryptography.hazmat.primitives import serialization; p="/etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem"; k=Ed25519PrivateKey.generate(); data=k.private_bytes(serialization.Encoding.PEM,serialization.PrivateFormat.PKCS8,serialization.NoEncryption()); fd=os.open(p,os.O_WRONLY|os.O_CREAT|os.O_EXCL,0o600); os.write(fd,data); os.fsync(fd); os.close(fd); os.chown(p,999,988); os.chmod(p,0o600); print("SIGNING_KEY_CREATED")'
