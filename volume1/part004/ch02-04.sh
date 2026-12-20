# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 2: The Test Copy and Stronger Input Validation
# Section: 2.3 Unit Tests for Input Validation
# Run on: security-core VM 220 (root)
# Script 4 of chapter 2 in this part

python3 - <<'PY'
import importlib.util

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

# 1. Integer validation
assert module.safe_integer(True, 0, 16) is None
assert module.safe_integer(False, 0, 16) is None
assert module.safe_integer("5", 0, 16) == 5
assert module.safe_integer("1.5", 0, 16) is None
assert module.safe_integer(-1, 0, 16) is None
print("Integer validation: PASS")

# 2. Text validation
assert module.safe_text("hello\nworld\t!") == "helloworld!"
assert module.safe_text("   ") is None
assert len(module.safe_text("A" * 5000)) == 4096
print("Text validation: PASS")

# 3. List limits
groups = module.safe_string_list(
    ["group"] * 100,
    max_items=64,
    item_limit=256,
)
assert len(groups) == 64
assert module.safe_string_list(["valid", 123]) == ["valid"]
print("List validation: PASS")

# 4. MITRE whitelist and limits
mitre = module.safe_mitre({
    "id": ["T1110"] * 50,
    "tactic": ["Credential Access"],
    "technique": ["Brute Force"],
    "unexpected": "must not survive",
})
assert len(mitre["id"]) == 32
assert "unexpected" not in mitre
assert "tactic" in mitre
print("MITRE validation: PASS")

# 5. Full event extraction
alert = {
    "id": "test-20261118-001",
    "timestamp": "2026-11-18T11:00:00.000+0000",
    "rule": {
        "id": "100106",
        "level": 12,
        "description": "Authentication failure",
        "groups": ["authentication_failed"],
        "mitre": {"id": ["T1110"]},
    },
    "agent": {"id": "004", "name": "postgresql"},
    "manager": {"name": "security-core"},
    "decoder": {"name": "json"},
    "data": {
        "srcip": "192.0.2.10",
        "srcport": "5432",
        "password": "must-not-be-stored",
        "command": "must-not-be-stored",
    },
    "full_log": "must-not-be-stored",
}

event = module.extract_event(alert)

assert event is not None
assert event["rule_id"] == 100106
assert event["rule_level"] == 12
assert event["srcip"] == "192.0.2.10"
assert event["srcport"] == 5432
assert "password" not in event
assert "command" not in event
assert "full_log" not in event
assert set(event.keys()) == {
    "event_id", "event_timestamp", "rule_id", "rule_level",
    "rule_description", "agent_id", "agent_name", "manager_name",
    "decoder_name", "rule_groups", "srcip", "srcport", "mitre",
}
print("Event extraction and sensitive-field exclusion: PASS")

print("ALL TESTS: PASS")
PY
