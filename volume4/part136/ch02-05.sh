# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 136 — Chapter 2: Matching the Test Tables
# Section: 2.1 The Gateway Tests
# Run on: VM 230
# Script 5 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: identify fixtures in the Integration class without actor_principal_id
# Changes: none

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; s=Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py").read_text(); start=s.index("class TestExecutionGatewayDatabaseIntegration("); end=s.index("class TestExecutionStateMigration(",start); block=s[start:end]; old="                    target_id TEXT NOT NULL,\n                    reason TEXT\n"; print("OLD_FIXTURE_COUNT:",block.count(old)); print("CLASS_RANGE:",start,end)'
