# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 1: Connectivity and the Collector's Settings
# Section: 1.2 Where the Collector Connects
# Run on: VM 220
# Script 2 of chapter 1 in this part

python3 - <<'PY'
import ast
from pathlib import Path

p = Path("/usr/local/lib/wazuh-collector/collector.py")
tree = ast.parse(p.read_text())

safe_keys = {"host", "hostaddr", "port", "dbname", "database", "user"}

for node in tree.body:
    if not isinstance(node, ast.Assign):
        continue
    if not any(isinstance(t, ast.Name) and t.id == "DB_CONFIG" for t in node.targets):
        continue

    if not isinstance(node.value, ast.Dict):
        print("DB_CONFIG is not a literal dictionary")
        break

    print("===== SAFE DB CONFIGURATION =====")
    for key_node, value_node in zip(node.value.keys, node.value.values):
        if not isinstance(key_node, ast.Constant):
            continue
        key = key_node.value
        if key not in safe_keys:
            continue

        if isinstance(value_node, ast.Constant):
            value = value_node.value
        elif isinstance(value_node, ast.Name):
            value = "<dynamic reference: " + value_node.id + ">"
        else:
            value = "<dynamic expression>"

        print(f"{key} = {value}")
    break
else:
    print("DB_CONFIG assignment not found")
PY
