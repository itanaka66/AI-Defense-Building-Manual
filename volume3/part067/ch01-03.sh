# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 67 — Chapter 1: Wazuh Manager and the Relay
# Section: 1.3 The Relay's GET and POST
# Run on: VM 220
# Script 3 of chapter 1 in this part

echo "===== VM220: TLS RELAY GET POST BEHAVIOR AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

p = Path("/opt/ai-defense-relay/relay.py")
tree = ast.parse(p.read_text(encoding="utf-8"))

cls = next(n for n in tree.body
           if isinstance(n, ast.ClassDef) and n.name == "RelayHandler")

for method_name in ("do_GET", "do_POST", "do_PUT", "do_DELETE"):
    method = next((n for n in cls.body
                   if isinstance(n, ast.FunctionDef) and n.name == method_name), None)
    print(f"\n--- {method_name} ---")
    if method is None:
        print("NOT_DEFINED")
        continue

    for node in ast.walk(method):
        if isinstance(node, ast.If):
            print(f"IF_CONDITION={ast.unparse(node.test)[:240]}")
        elif isinstance(node, ast.Call):
            func = ast.unparse(node.func)
            if any(x in func.lower() for x in (
                "send_json", "urlopen", "request", "json.loads",
                "json.dumps", "credential", "sanitize_alert"
            )):
                print(f"CALL={func}")
        elif isinstance(node, ast.Constant):
            if isinstance(node.value, (str, int)):
                v = node.value
                if isinstance(v, str) and (
                    v.startswith("/") or v in ("GET", "POST", "Unauthorized",
                                               "Not Found", "Method Not Allowed")
                ):
                    print(f"CONSTANT={v!r}")
                elif isinstance(v, int) and 100 <= v <= 599:
                    print(f"HTTP_STATUS={v}")

print("\n--- Helper function names and call relationships ---")
for node in tree.body:
    if isinstance(node, ast.FunctionDef):
        calls = sorted({
            ast.unparse(x.func)
            for x in ast.walk(node)
            if isinstance(x, ast.Call)
        })
        print(f"FUNCTION={node.name} CALLS={','.join(calls[:20])}")

print("\nSTATIC_ANALYSIS_ONLY=YES")
print("SOURCE_CONTENT_DISPLAYED=NO")
print("SECRET_VALUES_DISPLAYED=NO")
PY

echo
echo "--- Relay process health ---"
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
