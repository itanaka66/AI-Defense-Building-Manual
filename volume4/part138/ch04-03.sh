# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 4: Duplicates in the Notification Worker Tests
# Run on: VM 230
# Script 3 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: remove the 7 duplicate functions outside the class in the notification worker tests
# Changes: only the shadow's test_notification_worker.py. Backup taken beforehand

/opt/ai-defense-manager/venv/bin/python -c 'import ast; from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/tests/test_notification_worker.py"); b=Path(str(p)+".pre-remove-duplicates"); original=p.read_bytes(); assert b.is_file() and b.read_bytes()==original, "backup mismatch"; source=original.decode("utf-8"); tree=ast.parse(source); nodes=[n for n in tree.body if isinstance(n, ast.FunctionDef) and n.name.startswith("test_")]; expected=["test_successful_send_is_confirmed","test_successful_send_with_unconfirmed_database_update","test_smtp_failure_is_recorded","test_failure_record_database_error_propagates","test_stops_claiming_when_runtime_budget_is_insufficient","test_does_not_claim_when_initial_runtime_budget_is_insufficient","test_smtp_accepted_but_database_confirmation_crashes"]; assert [n.name for n in nodes]==expected, "unexpected top-level test functions"; assert nodes[0].lineno==312 and nodes[-1].end_lineno==440, "unexpected duplicate block boundaries"; lines=source.splitlines(keepends=True); del lines[311:440]; updated="".join(lines); ast.parse(updated); p.write_text(updated, encoding="utf-8"); print("Removed 7 top-level duplicate functions; class tests preserved; syntax OK")'
