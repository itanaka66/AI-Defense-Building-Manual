# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 177 — Chapter 2: Adding Them to DB Initialization
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; import ast,hashlib; p=Path("app/services/analysis_history.py"); q=Path("app/services/firewall_lifecycle.py"); s=p.read_text(); ast.parse(s); ast.parse(q.read_text()); needle="from app.services.firewall_lifecycle import initialize_schema as initialize_firewall_lifecycle_schema"; call="initialize_firewall_lifecycle_schema(conn)"; assert s.count(needle)==1 and s.count(call)==1; assert s.index(call)>s.index("initialize_schema(conn)"); print("PYTHON_SYNTAX: PASS"); print("LIFECYCLE_IMPORT_COUNT:",s.count(needle)); print("LIFECYCLE_INIT_CALL_COUNT:",s.count(call)); print("LIFECYCLE_MODULE_SHA256:",hashlib.sha256(q.read_bytes()).hexdigest()); print("ANALYSIS_HISTORY_LINES:",len(s.splitlines()))'
