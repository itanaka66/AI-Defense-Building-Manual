# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 46 — Chapter 3: Deciding the Fields to Pass to the LLM
# Section: 3.4 Trying the Conversion in Memory
# Run on: VM 220
# Script 4 of chapter 3 in this part

echo "===== LLM WHITELIST TRANSFORMATION DRY RUN ====="

python3 - <<'PY'
import json
from collections import Counter

SOURCE = "/var/ossec/logs/alerts/alerts.json"

ALLOWED_KEYS = {
    "timestamp",
    "rule_id",
    "severity",
    "groups",
    "description",
    "decoder",
    "agent_id",
}

FORBIDDEN_KEYS = {
    "full_log",
    "data",
    "predecoder",
    "location",
    "manager",
}

def transform(obj):
    rule = obj.get("rule") or {}
    decoder = obj.get("decoder") or {}
    agent = obj.get("agent") or {}

    return {
        "timestamp": obj.get("timestamp"),
        "rule_id": rule.get("id"),
        "severity": rule.get("level"),
        "groups": rule.get("groups"),
        "description": rule.get("description"),
        "decoder": decoder.get("name"),
        "agent_id": agent.get("id"),
    }

records = 0
transformed = 0
errors = Counter()
total_bytes = 0
max_bytes = 0

with open(SOURCE, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        records += 1

        try:
            source = json.loads(line)
            payload = transform(source)

            if set(payload) != ALLOWED_KEYS:
                errors["unexpected_or_missing_keys"] += 1

            if set(payload) & FORBIDDEN_KEYS:
                errors["forbidden_keys_present"] += 1

            encoded = json.dumps(
                payload,
                ensure_ascii=False,
                separators=(",", ":"),
                allow_nan=False,
            ).encode("utf-8")

            # Verify serialization by re-reading the JSON
            decoded = json.loads(encoded)

            if set(decoded) != ALLOWED_KEYS:
                errors["roundtrip_key_mismatch"] += 1

            total_bytes += len(encoded)
            max_bytes = max(max_bytes, len(encoded))
            transformed += 1

        except Exception:
            errors["transformation_error"] += 1

print(f"SOURCE_RECORDS={records}")
print(f"TRANSFORMED_RECORDS={transformed}")
print(f"TRANSFORMATION_ERRORS={errors['transformation_error']}")
print(f"KEY_SCHEMA_ERRORS={errors['unexpected_or_missing_keys']}")
print(f"FORBIDDEN_KEY_ERRORS={errors['forbidden_keys_present']}")
print(f"ROUNDTRIP_ERRORS={errors['roundtrip_key_mismatch']}")
print(f"TOTAL_SERIALIZED_BYTES={total_bytes}")
print(f"MAX_RECORD_BYTES={max_bytes}")
print("FILE_WRITTEN=NO")
print("DATABASE_WRITTEN=NO")
print("LLM_REQUEST_SENT=NO")
print("PAYLOAD_VALUES_DISPLAYED=NO")
PY
