# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 136 — Chapter 2: Matching the Test Tables
# Section: 2.1 The Gateway Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the audit principal column to the ordinary gateway fixture
# Changes: only TestExecutionGateway.setUp() in the shadow's tests/test_execution_gateway.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py"); s=p.read_text(); start=s.index("class TestExecutionGateway("); end=s.index("    def tearDown", start); block=s[start:end]; old="                target_id TEXT NOT NULL\n"; assert block.count(old)==1, "fixture target column mismatch"; block=block.replace(old, "                target_id TEXT NOT NULL,\n                actor_principal_id TEXT\n", 1); p.write_text(s[:start]+block+s[end:]); print("MAIN_FIXTURE_UPDATED")'
