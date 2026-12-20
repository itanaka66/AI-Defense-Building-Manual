# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 208 — Chapter 2: Checking with Real Signatures
# Section: 2.2 Fixing File Permissions
# Run on: VM 230
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager && sudo -u ai-defense ./venv/bin/python -c 'from app.services import analysis_history, action_approval, firewall_authorization_signer, firewall_authorization_outbox, firewall_claim_outbox; from app.services.execution_gateway import initialize_execution_schema; print("module_imports: OK")'
