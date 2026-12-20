# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 6: Boundary Values for Input Validation
# Section: 6.1 Boundary-Value Tests
# Run on: security-core VM 220 (root)
# Script 1 of chapter 6 in this part

python3 - <<'PY'
import copy
import importlib.util
from datetime import datetime

spec = importlib.util.spec_from_file_location(
    "collector_step330_25a",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

baseline = {
    "id": "step330-25a-test",
    "timestamp": "2026-11-19T07:00:00+09:00",
    "rule": {
        "id": "100001",
        "level": 10,
        "description": "test alert",
        "groups": ["syslog", "authentication"],
        "mitre": {
            "id": ["T1110"],
            "tactic": ["Credential Access"],
            "technique": ["Brute Force"],
            "unexpected": "must not persist",
        },
    },
    "agent": {"id": "001", "name": "test-agent"},
    "manager": {"name": "test-manager"},
    "decoder": {"name": "test-decoder"},
    "data": {"srcip": "192.0.2.10", "srcport": 443},
    "full_log": "must never persist",
    "unexpected": {"secret": "must never persist"},
}

# 1. Valid baseline.
event = c.extract_event(copy.deepcopy(baseline))
assert event is not None
assert isinstance(event["event_timestamp"], datetime)
print("PASS: valid baseline accepted")

# 2. Invalid top-level structures.
for value in (None, [], "text", 123):
    assert c.extract_event(value) is None
print("PASS: non-object top-level input rejected")

# 3. Required nested objects.
for key in ("rule", "agent", "manager", "decoder"):
    test = copy.deepcopy(baseline)
    test[key] = []
    assert c.extract_event(test) is None
print("PASS: invalid required nested objects rejected")

# 4. Invalid required numeric fields.
for key, value in (
    ("id", True),
    ("id", -1),
    ("id", 2147483648),
    ("id", "1;DROP"),
    ("level", True),
    ("level", 17),
    ("level", -1),
):
    test = copy.deepcopy(baseline)
    test["rule"][key] = value
    assert c.extract_event(test) is None
print("PASS: invalid rule IDs and levels rejected")

# 5. Invalid timestamps.
for value in (
    None,
    "",
    "not-a-timestamp",
    "2026-11-19T07:00:00",
    "x" * 65,
):
    test = copy.deepcopy(baseline)
    test["timestamp"] = value
    assert c.extract_event(test) is None
print("PASS: invalid timestamps rejected")

# 6. Text length and control-character handling.
test = copy.deepcopy(baseline)
test["rule"]["description"] = "A" * 5000 + "\x00"
event = c.extract_event(test)
assert event is not None
assert len(event["rule_description"]) == 4096
assert "\x00" not in event["rule_description"]
print("PASS: text sanitized and limited to 4096 characters")

# 7. String-list limits.
test = copy.deepcopy(baseline)
test["rule"]["groups"] = ["G" + str(i) for i in range(100)]
event = c.extract_event(test)
assert len(event["rule_groups"]) == 64
print("PASS: rule groups limited to 64 items")

# 8. Invalid IP and port.
test = copy.deepcopy(baseline)
test["data"] = {"srcip": "999.999.999.999", "srcport": 70000}
event = c.extract_event(test)
assert event["srcip"] is None
assert event["srcport"] is None
print("PASS: invalid IP and port discarded")

# 9. Unexpected fields never enter the output.
event = c.extract_event(copy.deepcopy(baseline))
allowed = {
    "event_id", "event_timestamp", "rule_id", "rule_level",
    "rule_description", "agent_id", "agent_name", "manager_name",
    "decoder_name", "rule_groups", "srcip", "srcport", "mitre",
}
assert set(event) == allowed
assert "full_log" not in event
assert "unexpected" not in event
mitre = event["mitre"].obj
assert "unexpected" not in mitre
print("PASS: output restricted to whitelist fields")

print("PASS: STEP330-25A ALL TESTS")
PY
