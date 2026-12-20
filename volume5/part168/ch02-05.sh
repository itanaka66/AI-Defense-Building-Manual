# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 2: Taking Before Sending
# Section: 2.3 Registering Only from unknown
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_outbox.py"); s=p.read_text(); old="""    \"\"\"Atomically mark a pending authorization registered after verification.\"\"\"\n"""; new="""    \"\"\"Atomically mark an attempted authorization registered after verification.\"\"\"\n"""; assert s.count(old)==1; s=s.replace(old,new); old="""          AND status = '\''pending'\''\n        \"\"\",\n        (registered_at, response_json, operation_id, request_digest),\n"""; new="""          AND status = '\''unknown'\''\n        \"\"\",\n        (registered_at, response_json, operation_id, request_digest),\n"""; assert s.count(old)==1; p.write_text(s.replace(old,new)); print("UPDATED: registration transition now requires unknown state")'
