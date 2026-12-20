# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 6: Boundary Values for Input Validation
# Section: 6.2 Oversized Input and Abnormal Nesting
# Run on: security-core VM 220 (root)
# Script 2 of chapter 6 in this part

python3 - <<'PY'
import copy
import importlib.util

spec = importlib.util.spec_from_file_location(
    "collector_step330_25b",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

baseline = {
    "id": "step330-25b-test",
    "timestamp": "2026-11-19T07:00:00+09:00",
    "rule": {
        "id": 100001,
        "level": 10,
        "description": "normal",
        "groups": ["normal"],
        "mitre": {},
    },
    "agent": {"id": "001", "name": "agent"},
    "manager": {"name": "manager"},
    "decoder": {"name": "decoder"},
    "data": {},
}

# 1. Oversized description is bounded.
test = copy.deepcopy(baseline)
test["rule"]["description"] = "A" * 900_000
event = c.extract_event(test)
assert event is not None
assert len(event["rule_description"]) == 4096
print("PASS: oversized description bounded")

# 2. Large group list is bounded.
test = copy.deepcopy(baseline)
test["rule"]["groups"] = ["G" + str(i) for i in range(100_000)]
event = c.extract_event(test)
assert len(event["rule_groups"]) == 64
print("PASS: large group list bounded to 64 items")

# 3. Oversized MITRE arrays are bounded by key.
test = copy.deepcopy(baseline)
test["rule"]["mitre"] = {
    "id": ["I"] * 1000,
    "tactic": ["T"] * 1000,
    "technique": ["X"] * 1000,
}
event = c.extract_event(test)
mitre = event["mitre"].obj
assert len(mitre["id"]) == 32
assert len(mitre["tactic"]) == 16
assert len(mitre["technique"]) == 32
print("PASS: MITRE arrays bounded by key")

# 4. Unexpected deeply nested data is ignored.
test = copy.deepcopy(baseline)
test["unexpected"] = {
    "level1": {
        "level2": {
            "level3": ["secret"] * 1000
        }
    }
}
test["data"] = {
    "srcip": {"nested": "192.0.2.1"},
    "srcport": ["443"],
    "unexpected": {"secret": "value"},
}
event = c.extract_event(test)
assert event is not None
assert event["srcip"] is None
assert event["srcport"] is None
assert set(event) == {
    "event_id", "event_timestamp", "rule_id", "rule_level",
    "rule_description", "agent_id", "agent_name", "manager_name",
    "decoder_name", "rule_groups", "srcip", "srcport", "mitre",
}
print("PASS: nested unexpected structures ignored")

# 5. Wrong types in optional fields do not crash extraction.
test = copy.deepcopy(baseline)
test["rule"]["description"] = {"text": "unexpected"}
test["rule"]["groups"] = {"not": "a list"}
test["rule"]["mitre"] = ["not", "a", "dict"]
test["data"] = "not a dictionary"
event = c.extract_event(test)
assert event is not None
assert event["rule_description"] is None
assert event["rule_groups"] == []
assert event["srcip"] is None
assert event["srcport"] is None
assert event["mitre"].obj == {}
print("PASS: malformed optional fields safely discarded")

# 6. Non-string MITRE entries are discarded.
test = copy.deepcopy(baseline)
test["rule"]["mitre"] = {
    "id": [None, 123, "T1110"],
    "tactic": {"unexpected": "object"},
    "technique": ["Valid", False],
}
event = c.extract_event(test)
mitre = event["mitre"].obj
assert mitre["id"] == ["T1110"]
assert "tactic" not in mitre
assert mitre["technique"] == ["Valid"]
print("PASS: malformed MITRE entries filtered")

print("PASS: STEP330-25B ALL TESTS")
PY
