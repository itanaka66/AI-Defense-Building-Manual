# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 136 — Chapter 2: Matching the Test Tables
# Section: 2.1 The Gateway Tests
# Run on: VM 230
# Script 6 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix the 5 test fixtures in the Integration class
# Changes: only 5 places in the Integration class of the shadow's tests/test_execution_gateway.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py"); s=p.read_text(); start=s.index("class TestExecutionGatewayDatabaseIntegration("); end=s.index("class TestExecutionStateMigration(",start); block=s[start:end]; old="                    target_id TEXT NOT NULL,\n                    reason TEXT\n"; new="                    target_id TEXT NOT NULL,\n                    reason TEXT,\n                    actor_principal_id TEXT\n"; assert block.count(old)==5, "expected exactly five legacy integration fixtures"; block=block.replace(old,new); p.write_text(s[:start]+block+s[end:]); print("INTEGRATION_FIXTURES_UPDATED: 5")'
