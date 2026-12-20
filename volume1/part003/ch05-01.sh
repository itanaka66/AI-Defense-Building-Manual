# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 5: Examining the Alert Structure and Creating the Storage Table
# Section: 5.1 Checking the Structure of the Alert File
# Run on: security-core VM 220 (root)
# Script 1 of chapter 5 in this part

python3 - <<'PY'
import json
from pathlib import Path

p = Path("/var/ossec/logs/alerts/alerts.json")
print("FILE_EXISTS:", p.is_file())

if not p.is_file():
    raise SystemExit("alerts.json not found")

print("FILE_SIZE:", p.stat().st_size)

lines = p.read_text(errors="replace").splitlines()
valid = []

for line in lines[-100:]:
    try:
        obj = json.loads(line)
        valid.append(obj)
    except (json.JSONDecodeError, ValueError):
        continue

print("VALID_RECENT_ALERTS:", len(valid))

for i, obj in enumerate(valid[-3:], 1):
    print(f"\n===== ALERT {i} =====")
    print("TOP_LEVEL_KEYS:", sorted(obj.keys()))

    for key in ("rule", "agent", "manager", "data", "decoder", "location"):
        value = obj.get(key)
        if isinstance(value, dict):
            print(f"{key.upper()}_KEYS:", sorted(value.keys()))
        elif value is not None:
            print(f"{key.upper()}_TYPE:", type(value).__name__)

    print("ID:", obj.get("id"))
    print("TIMESTAMP:", obj.get("timestamp"))

    rule = obj.get("rule")
    if isinstance(rule, dict):
        print("RULE_ID:", rule.get("id"))
        print("RULE_LEVEL:", rule.get("level"))
        print("RULE_DESCRIPTION:", rule.get("description"))

    agent = obj.get("agent")
    if isinstance(agent, dict):
        print("AGENT_ID:", agent.get("id"))
        print("AGENT_NAME:", agent.get("name"))
PY
