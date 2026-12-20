# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 136 — Chapter 2: Matching the Test Tables
# Section: 2.1 The Gateway Tests
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the audit principal column to the Cancellation / Timeout fixtures
# Changes: only the 2 relevant classes in the shadow's tests/test_execution_gateway.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py"); s=p.read_text(); specs=[("class TestExecutionCancellation(", "class TestExecutionTimeoutRecovery("), ("class TestExecutionTimeoutRecovery(", "class TestExecutionRecoveryResolution(")]; parts=[]; pos=0
for start_name,end_name in specs:
    start=s.index(start_name); end=s.index(end_name,start); block=s[start:end]; old="                target_id TEXT NOT NULL\n"; assert block.count(old)==1, start_name+" fixture mismatch"; block=block.replace(old,"                target_id TEXT NOT NULL,\n                actor_principal_id TEXT\n",1); parts.append((start,end,block))
for start,end,block in reversed(parts):
    s=s[:start]+block+s[end:]
p.write_text(s); print("CANCELLATION_AND_TIMEOUT_FIXTURES_UPDATED")'
