# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 166 — Chapter 1: Fixing the Sending Process
# Section: 1.5 DB Errors
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_transport.py"); s=p.read_text(); s=s.replace("import json\nimport subprocess\n", "import json\nimport sqlite3\nimport subprocess\n", 1); old="            except (AuthorizationOutboxError, OSError):\n                failed += 1\n"; new="            except (AuthorizationOutboxError, sqlite3.Error, OSError):\n                failed += 1\n"; assert s.count(old)==1, "expired handler anchor mismatch"; s=s.replace(old,new,1); old2="            AuthorizationOutboxError,\n            OSError,\n"; new2="            AuthorizationOutboxError,\n            sqlite3.Error,\n            OSError,\n"; assert s.count(old2)==1, "outer handler anchor mismatch"; s=s.replace(old2,new2,1); p.write_text(s); print("Added SQLite error handling to transport DB operations")'
