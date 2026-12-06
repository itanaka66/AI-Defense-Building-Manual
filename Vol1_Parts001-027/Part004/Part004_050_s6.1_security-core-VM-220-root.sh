python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/tmp/wazuh-collector-hardening-test.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

for node in ast.walk(tree):
    if isinstance(node, ast.Constant) and isinstance(node.value, str):
        value = node.value.lower()

        if "full_log" in value:
            print("FULL_LOG reference:", repr(node.value))

        if "insert into incident.alert_events" in value:
            print("\n=== INSERT SQL ===")
            print(node.value)

        if "logging." in value and any(
            word in value for word in (
                "password", "token", "secret", "credential"
            )
        ):
            print("REVIEW LOG STRING:", repr(node.value))

print("\n=== CHECK COMPLETE ===")
PY
