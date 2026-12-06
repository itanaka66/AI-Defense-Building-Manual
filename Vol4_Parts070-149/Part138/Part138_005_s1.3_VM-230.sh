# Run on: ai-defense-manager VM
# Run as: root
# Purpose: match the API token service test fixture to the shadow DB schema
# Changes: only the shadow's tests/test_api_tokens.py. Creates a pre-change backup

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/tests/test_api_tokens.py"); s=p.read_text(); old="                    target_id TEXT NOT NULL\n                )\n"; new="                    target_id TEXT NOT NULL,\n                    actor_principal_id TEXT\n                )\n"; assert s.count(old)==1, "fixture schema pattern mismatch"; backup=p.with_name(p.name+".pre-audit-principal"); assert not backup.exists(), "backup already exists"; backup.write_text(s); p.write_text(s.replace(old,new,1)); print("FIXTURE_UPDATED"); print("BACKUP="+str(backup))'
