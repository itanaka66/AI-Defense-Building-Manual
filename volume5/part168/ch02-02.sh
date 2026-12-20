# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 168 — Chapter 2: Taking Before Sending
# Section: 2.2 Tests for the Taking Function
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorization_outbox_state.py"); s=p.read_text(); old="    enqueue_authorization,\n    get_pending_authorizations,\n"; new="    enqueue_authorization,\n    claim_pending_authorization,\n    get_pending_authorizations,\n"; assert s.count(old)==1; p.write_text(s.replace(old,new)); print("UPDATED: claim_pending_authorization import added")'
