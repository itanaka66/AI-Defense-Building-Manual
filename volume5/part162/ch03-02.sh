# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 162 — Chapter 3: API Tests
# Section: 3.2 Fixing the Test Setup
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("tests/test_firewall_authorizations_api.py"); s=p.read_text(); old="from app.services import api_tokens\n"; new="from app.services import analysis_history, api_tokens\n"; assert s.count(old)==1; s=s.replace(old,new); old2="        cls.token_patch = patch.object(api_tokens, \"DB_PATH\", cls.db_path)\n        cls.token_patch.start()\n        api_tokens.initialize_api_token_store()\n"; new2="        cls.analysis_patch = patch.object(analysis_history, \"DB_PATH\", cls.db_path)\n        cls.analysis_patch.start()\n        analysis_history.initialize_database()\n\n        cls.token_patch = patch.object(api_tokens, \"DB_PATH\", cls.db_path)\n        cls.token_patch.start()\n        api_tokens.initialize_api_token_store()\n"; assert s.count(old2)==1; p.write_text(s.replace(old2,new2))'
