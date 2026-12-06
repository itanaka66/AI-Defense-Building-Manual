# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the audit principal column to the execution API test DB
# Changes: only 1 audit_logs definition in the shadow's tests/test_execution_api.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_api.py"); s=p.read_text(); old="                target_id TEXT NOT NULL,\n                reason TEXT\n"; new="                target_id TEXT NOT NULL,\n                reason TEXT,\n                actor_principal_id TEXT\n"; assert s.count(old)==1, "expected exactly one API audit fixture"; p.write_text(s.replace(old,new,1)); print("EXECUTION_API_FIXTURE_UPDATED")'
