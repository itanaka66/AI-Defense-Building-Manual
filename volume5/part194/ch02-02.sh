# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 194 — Chapter 2: Functions That Change the State
# Section: 2.1 Adding the Functions
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 -c 'import ast; from pathlib import Path; p=Path("app/services/firewall_claim_outbox.py"); s=p.read_text(); tree=ast.parse(s); names=[n.name for n in tree.body if isinstance(n,(ast.FunctionDef,ast.AsyncFunctionDef))]; required=["initialize_schema","enqueue_claim","get_pending_claims","get_unknown_claims","claim_pending","mark_claimed","mark_recovery_required"]; print("syntax: OK"); print("functions:", {n:n in names for n in required}); print("duplicate definitions:", sorted({n for n in names if names.count(n)>1})); print("lines:", len(s.splitlines()))'
