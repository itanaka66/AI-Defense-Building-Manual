# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 242 — Chapter 2: Placing the Test Public Key on VM 230
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && AIDM_FIREWALL_EVIDENCE_PUBLIC_KEY_FILE=/etc/ai-defense-manager/credentials/firewall-evidence-test-ed25519.pub venv/bin/python -c 'from app.core.config import settings; from app.services.firewall_inspect_evidence import _load_public_key; from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey; assert settings.firewall_evidence_public_key_file == "/etc/ai-defense-manager/credentials/firewall-evidence-test-ed25519.pub"; assert isinstance(_load_public_key(), Ed25519PublicKey); print("TEST_PUBLIC_KEY_ENV_SELECTION_PASS")'
