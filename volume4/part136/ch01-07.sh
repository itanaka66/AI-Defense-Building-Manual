# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 136 — Chapter 1: Changing the Audit Function
# Run on: VM 230
# Script 7 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: pass the principal from the 5 user operations to the audit helper
# Changes: only the shadow's app/services/execution_gateway.py. Production unchanged

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/app/services/execution_gateway.py"); s=p.read_text(); pairs=[("_audit(conn, executor_id, \"execution_claimed\", execution_id)","_audit(conn, executor_id, \"execution_claimed\", execution_id, executor_principal_id)"),("_audit(conn, executor_id, \"execution_started\", execution_id)","_audit(conn, executor_id, \"execution_started\", execution_id, executor_principal_id)"),("_audit(conn, executor_id, f\"execution_{status}\", execution_id)","_audit(conn, executor_id, f\"execution_{status}\", execution_id, executor_principal_id)"),("_audit(conn, executor_id, audit_action, execution_id)","_audit(conn, executor_id, audit_action, execution_id, executor_principal_id)"),("_audit(conn, executor_id, \"execution_cancelled_confirmed\", execution_id)","_audit(conn, executor_id, \"execution_cancelled_confirmed\", execution_id, executor_principal_id)")]; [(None if s.count(a)==1 else (_ for _ in ()).throw(AssertionError(f"expected one occurrence: {a}"))) for a,b in pairs]; [(None) for a,b in pairs]; t=s; exec("for a,b in pairs:\n t=t.replace(a,b,1)"); p.write_text(t); print("PRINCIPAL_AUDIT_CALLS_UPDATED", len(pairs))'
