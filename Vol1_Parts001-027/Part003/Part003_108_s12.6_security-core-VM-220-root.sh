echo "===== STATE FILE METADATA ====="
stat -c 'Owner=%U Group=%G Mode=%a Size=%s Modified=%y' \
  /var/lib/wazuh-collector/state.json

echo
echo "===== STATE FILE JSON STRUCTURE ====="
python3 - <<'PY'
import json

path = "/var/lib/wazuh-collector/state.json"

with open(path, encoding="utf-8") as f:
    state = json.load(f)

print("Valid JSON: True")
print("Top-level type:", type(state).__name__)

if isinstance(state, dict):
    print("Top-level keys:", sorted(state.keys()))
    print("Field types:", {
        k: type(v).__name__ for k, v in state.items()
    })
PY
