# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 2: APIs and Input Shapes
# Section: 2.1 List of APIs
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== AI DEFENSE MANAGER OPENAPI ROUTE INVENTORY ====="

python3 - <<'PY'
import json
import urllib.request

url = "http://127.0.0.1:8000/openapi.json"

try:
    with urllib.request.urlopen(url, timeout=5) as response:
        spec = json.load(response)
except Exception as exc:
    print("OPENAPI_READ_FAILED=" + type(exc).__name__)
    raise SystemExit(0)

print("API_TITLE=" + str(spec.get("info", {}).get("title", "unknown")))
print("API_VERSION=" + str(spec.get("info", {}).get("version", "unknown")))

paths = spec.get("paths", {})
print(f"PATH_COUNT={len(paths)}")

for path, methods in sorted(paths.items()):
    for method, operation in sorted(methods.items()):
        if method.lower() not in {
            "get", "post", "put", "patch", "delete", "options", "head"
        }:
            continue

        tags = operation.get("tags", [])
        operation_id = operation.get("operationId", "")
        request_body = operation.get("requestBody", {})
        body_required = request_body.get("required", False)

        print(
            f"{method.upper():7} {path} "
            f"TAGS={','.join(tags)} "
            f"OPERATION_ID={operation_id} "
            f"REQUEST_BODY={bool(request_body)} "
            f"BODY_REQUIRED={body_required}"
        )

print("SCHEMA_PROPERTY_VALUES_DISPLAYED=NO")
print("REQUEST_EXAMPLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
