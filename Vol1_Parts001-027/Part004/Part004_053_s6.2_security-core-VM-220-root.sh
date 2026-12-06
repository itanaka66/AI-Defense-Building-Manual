python3 - <<'PY'
import importlib.util
import json

path = "/tmp/wazuh-collector-hardening-test.py"
spec = importlib.util.spec_from_file_location("collector_test", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

secret = "DO_NOT_STORE_SECRET_7f3a"

alert = {
    "id": "1795000021.999999",
    "timestamp": "2026-11-18T12:00:00+00:00",
    "full_log": secret,
    "command": secret,
    "password": secret,
    "user": secret,
    "rule": {
        "id": "100106",
        "level": 12,
        "description": "Authentication failure",
        "groups": ["authentication_failed"],
        "mitre": {
            "id": ["T1110"],
            "tactic": ["Credential Access"],
            "technique": ["Brute Force"],
            "unexpected": secret,
        },
        "unexpected": secret,
    },
    "agent": {"id": "004", "name": "postgresql"},
    "manager": {"name": "security-core"},
    "decoder": {"name": "postgresql"},
    "data": {
        "srcip": "192.0.2.10",
        "srcport": "5432",
        "password": secret,
        "query": secret,
        "unexpected": secret,
    },
    "unexpected": secret,
}

event = module.extract_event(alert)

assert event is not None
assert secret not in json.dumps(
    event,
    default=str,
)

expected = {
    "event_id",
    "event_timestamp",
    "rule_id",
    "rule_level",
    "rule_description",
    "agent_id",
    "agent_name",
    "manager_name",
    "decoder_name",
    "rule_groups",
    "srcip",
    "srcport",
    "mitre",
}

assert set(event) == expected
assert event["srcip"] == "192.0.2.10"
assert event["srcport"] == 5432

print("SECRET VALUE EXCLUSION: PASS")
print("UNKNOWN FIELD EXCLUSION: PASS")
print("EXACT 13-FIELD WHITELIST: PASS")
print("VALIDATED IP/PORT EXTRACTION: PASS")
print("SENSITIVE DATA TEST: PASS")
PY
