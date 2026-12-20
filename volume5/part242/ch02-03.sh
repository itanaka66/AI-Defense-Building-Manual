# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 242 — Chapter 2: Placing the Test Public Key on VM 230
# Run on: VM 230
# Script 3 of chapter 2 in this part

set -eu
umask 077
set -o noclobber
printf '%s' 'LS0tLS1CRUdJTiBQVUJMSUMgS0VZLS0tLS0KTUNvd0JRWURLMlZ3QXlFQTN2aWlkZGJTaGt3NWxiaWxnUExrcWdzRnpGcE9RRm1hR0tCbHREUG9TNEE9Ci0tLS0tRU5EIFBVQkxJQyBLRVktLS0tLQo=' | base64 -d > /etc/ai-defense-manager/credentials/firewall-evidence-test-ed25519.pub
chown root:root /etc/ai-defense-manager/credentials/firewall-evidence-test-ed25519.pub
chmod 0644 /etc/ai-defense-manager/credentials/firewall-evidence-test-ed25519.pub
python3 -c 'from cryptography.hazmat.primitives import serialization; p="/etc/ai-defense-manager/credentials/firewall-evidence-test-ed25519.pub"; k=serialization.load_pem_public_key(open(p,"rb").read()); from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey; assert isinstance(k,Ed25519PublicKey); print("ED25519_PUBLIC_KEY_PARSE_PASS")'
stat -c '%n owner=%U:%G mode=%a size=%s' /etc/ai-defense-manager/credentials/firewall-evidence-test-ed25519.pub
