# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 2: APIs and Input Shapes
# Section: 2.2 Input Shape
# Run on: VM 230
# Script 2 of chapter 2 in this part

echo "===== EXISTING API INPUT SCHEMA INVENTORY ====="

python3 - <<'PY'
import json
import urllib.request

url = "http://127.0.0.1:8000/openapi.json"

with urllib.request.urlopen(url, timeout=5) as response:
    spec = json.load(response)

schemas = spec.get("components", {}).get("schemas", {})

print("===== REQUEST BODY REFERENCES =====")
for path, methods in sorted(spec.get("paths", {}).items()):
    for method, operation in sorted(methods.items()):
        body = operation.get("requestBody")
        if not body:
            continue

        content = body.get("content", {})
        for content_type, details in content.items():
            schema = details.get("schema", {})
            print(
                f"{method.upper()} {path} "
                f"CONTENT_TYPE={content_type} "
                f"SCHEMA_REF={schema.get('$ref', 'inline')}"
            )

print("\n===== COMPONENT SCHEMAS =====")
for name, schema in sorted(schemas.items()):
    print(f"\nSCHEMA={name}")
    print(f"TYPE={schema.get('type', 'unspecified')}")
    print(f"REQUIRED_FIELDS={','.join(schema.get('required', []))}")

    for prop, definition in sorted(schema.get("properties", {}).items()):
        prop_type = definition.get("type", "unspecified")
        if "$ref" in definition:
            prop_type = definition["$ref"]
        elif "items" in definition:
            item_type = definition["items"].get(
                "type",
                definition["items"].get("$ref", "unspecified")
            )
            prop_type += f"[{item_type}]"

        print(f"  FIELD={prop} TYPE={prop_type}")

print("\nVALUES_AND_EXAMPLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("DATABASE_CONTENT_DISPLAYED=NO")
PY
