# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 8: Creating the Collector
# Section: 8.7 Testing That Sensitive Information Is Not Stored
# Run on: security-core VM 220 (root)
# Script 12 of chapter 8 in this part

python3 - <<'PY'
import importlib.util

path = "/usr/local/lib/wazuh-collector/collector.py"
spec = importlib.util.spec_from_file_location("collector", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

sample = {
    "id": "1794989242.2755502",
    "timestamp": "2026-11-18T10:30:00.000+0000",
    "agent": {"id": "004", "name": "postgresql"},
    "manager": {"name": "security-core"},
    "decoder": {"name": "postgresql"},
    "rule": {
        "id": "100106",
        "level": 12,
        "description": "PostgreSQL authentication failure test",
        "groups": ["postgresql", "authentication_failed"],
        "mitre": {
            "id": ["T1110"],
            "tactic": ["Credential Access"],
            "technique": ["Brute Force"]
        }
    },
    "data": {
        "srcip": "192.0.2.10",
        "srcport": "54321",
        "command": "SENSITIVE_COMMAND",
        "pwd": "SENSITIVE_PASSWORD",
        "tty": "SENSITIVE_TTY",
        "dstuser": "SENSITIVE_USER"
    },
    "full_log": "SENSITIVE_FULL_LOG"
}

event = module.extract_event(sample)

assert event is not None
assert event["srcip"] == "192.0.2.10"
assert event["srcport"] == 54321

expected = {
    "event_id", "event_timestamp", "rule_id", "rule_level",
    "rule_description", "agent_id", "agent_name", "manager_name",
    "decoder_name", "rule_groups", "srcip", "srcport", "mitre"
}
assert set(event.keys()) == expected

serialized = repr(event)
for forbidden in (
    "SENSITIVE_COMMAND",
    "SENSITIVE_PASSWORD",
    "SENSITIVE_TTY",
    "SENSITIVE_USER",
    "SENSITIVE_FULL_LOG"
):
    assert forbidden not in serialized

assert event["mitre"].obj["id"] == ["T1110"]

print("PASS: allowed fields extracted")
print("PASS: sensitive data excluded")
print("PASS: source IP and port validated")
print("PASS: MITRE fields extracted")
print("PASS: exact database field whitelist")
PY
