# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 5: Testing with Synthetic Events
# Section: 5.1 26 Unit Tests
# Run on: VM 230
# Script 1 of chapter 5 in this part

echo "===== SYNTHETIC WAZUH NORMALIZATION TESTS ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import unittest
from datetime import datetime, timezone

from app.services.wazuh_relay import _convert_alert
from app.services.ai_analysis import (
    AIAnalysisError,
    _build_event_payload,
)
from app.schemas.security_event import SecurityEvent
from app.services.event_sanitizer import sanitize_event_summary


BASE_ALERT = {
    "timestamp": "2026-11-23T12:00:00+09:00",
    "rule.id": "100103",
    "rule.level": 7,
    "rule.groups": ["postgresql", "error"],
    "rule.description": "PostgreSQL ERROR event detected",
    "decoder.name": "json",
    "agent.id": "001",
}


class WazuhNormalizationTests(unittest.TestCase):

    def test_postgresql_category(self):
        event = _convert_alert(BASE_ALERT)
        self.assertEqual(event.event_category, "database")

    def test_virtualization_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["syslog", "proxmox-ve"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "virtualization_management",
        )

    def test_authentication_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["authentication_failed"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "authentication",
        )

    def test_remote_access_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["sshd"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "remote_access",
        )

    def test_privilege_escalation_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["sudo"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "privilege_escalation",
        )

    def test_account_management_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["useradd"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "account_management",
        )

    def test_category_precedence(self):
        alert = {
            **BASE_ALERT,
            "rule.groups": ["sudo", "pam", "postgresql"],
        }
        self.assertEqual(
            _convert_alert(alert).event_category,
            "authentication",
        )

    def test_generic_groups_fallback(self):
        alert = {
            **BASE_ALERT,
            "rule.groups": ["syslog", "local", "error", "access_control"],
        }
        self.assertEqual(_convert_alert(alert).event_category, "other")

    def test_missing_groups_rejected(self):
        alert = dict(BASE_ALERT)
        del alert["rule.groups"]
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_non_list_groups_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": "postgresql"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_too_many_groups_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": ["syslog"] * 33}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_malformed_group_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": ["postgresql;sudo"]}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_non_string_group_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": ["postgresql", 7]}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_invalid_timestamp_rejected(self):
        alert = {**BASE_ALERT, "timestamp": "not-a-timestamp"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_timezone_required(self):
        alert = {**BASE_ALERT, "timestamp": "2026-11-23T12:00:00"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_boolean_level_rejected(self):
        alert = {**BASE_ALERT, "rule.level": True}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_out_of_range_level_rejected(self):
        alert = {**BASE_ALERT, "rule.level": 17}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_invalid_rule_id_rejected(self):
        alert = {**BASE_ALERT, "rule.id": "100;103"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_invalid_agent_id_rejected(self):
        alert = {**BASE_ALERT, "agent.id": "../001"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_hostile_extra_fields_ignored(self):
        alert = {
            **BASE_ALERT,
            "agent.name": "hostile-agent-name",
            "location": "/private/path",
            "full_log": "synthetic raw log",
            "data": {"command": "synthetic command"},
            "predecoder": {"hostname": "synthetic-host"},
            "agent.ip": "203.0.113.77",
        }
        event = _convert_alert(alert)
        self.assertEqual(event.agent_id, "001")
        self.assertIsNone(event.agent_name)
        self.assertIsNone(event.source_ip)
        self.assertIsNone(event.destination_ip)

    def test_ai_payload_exact_allowlist(self):
        event = _convert_alert(BASE_ALERT)
        payload = _build_event_payload(event)
        self.assertEqual(
            set(payload),
            {
                "event_id",
                "observed_at",
                "severity",
                "rule_id",
                "event_category",
                "event_summary",
            },
        )

    def test_ai_rejects_unknown_wazuh_category(self):
        event = SecurityEvent(
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="unexpected_category",
            event_summary="Synthetic event",
        )
        with self.assertRaises(AIAnalysisError):
            _build_event_payload(event)

    def test_ai_rejects_wazuh_agent_name(self):
        event = SecurityEvent(
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="authentication",
            event_summary="Synthetic event",
            agent_name="synthetic-agent",
        )
        with self.assertRaises(AIAnalysisError):
            _build_event_payload(event)

    def test_ai_rejects_wazuh_source_ip(self):
        event = SecurityEvent(
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="authentication",
            event_summary="Synthetic event",
            source_ip="203.0.113.77",
        )
        with self.assertRaises(AIAnalysisError):
            _build_event_payload(event)

    def test_non_wazuh_category_remains_unrestricted(self):
        event = SecurityEvent(
            source="prometheus",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="custom_prometheus_category",
            event_summary="Synthetic monitoring event",
        )
        payload = _build_event_payload(event)
        self.assertEqual(
            payload["event_category"],
            "custom_prometheus_category",
        )

    def test_sanitizer_redacts_synthetic_secret_and_ip(self):
        original = (
            "Synthetic alert from 203.0.113.77 "
            "password=SuperSecret123"
        )
        sanitized = sanitize_event_summary(original)
        self.assertNotIn("203.0.113.77", sanitized)
        self.assertNotIn("SuperSecret123", sanitized)


suite = unittest.defaultTestLoader.loadTestsFromTestCase(
    WazuhNormalizationTests
)
result = unittest.TextTestRunner(verbosity=2).run(suite)

print()
print(f"TESTS_RUN={result.testsRun}")
print(f"TEST_FAILURES={len(result.failures)}")
print(f"TEST_ERRORS={len(result.errors)}")

if not result.wasSuccessful():
    print("SYNTHETIC_TEST_RESULT=FAIL")
else:
    print("SYNTHETIC_TEST_RESULT=PASS")
PY

echo
echo "===== POST-TEST FILE HASHES ====="
sha256sum \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
