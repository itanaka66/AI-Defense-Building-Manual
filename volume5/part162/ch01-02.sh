# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 162 — Chapter 1: Separating the Error Types
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_signer.py"); s=p.read_text(); old="from app.services.execution_gateway import (\n    ExecutionIntegrityError,\n    claim_execution_for_authorization_in_transaction,\n)"; new="from app.services.execution_gateway import (\n    ExecutionConflictError,\n    ExecutionIntegrityError,\n    ProposalNotApprovedError,\n    claim_execution_for_authorization_in_transaction,\n)"; assert s.count(old)==1; s=s.replace(old,new); old2="    except (ExecutionIntegrityError, FirewallAuthorizationSigningError):"; new2="    except (\n        ProposalNotApprovedError,\n        ExecutionConflictError,\n        ExecutionIntegrityError,\n        FirewallAuthorizationSigningError,\n    ):"; assert s.count(old2)==1; p.write_text(s.replace(old2,new2))'
