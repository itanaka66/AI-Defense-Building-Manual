# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 170 — Chapter 3: Tests
# Section: 3.1 Authorization ID and lookup over SSH
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_transport.py"); s=p.read_text(); assert "import json\n" in s; assert "import re\n" not in s; p.write_text(s.replace("import json\n", "import json\nimport re\n", 1)); print("UPDATED: imported re")'
