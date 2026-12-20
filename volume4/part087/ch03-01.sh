# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 3: Keeping History from the Monitoring CLI
# Section: 3.1 Integration Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/dependency_history.py")
source = path.read_text(encoding="utf-8")

old = '            if old_status != "unknown" and old_status != new_status:\n'
new = '''            is_incident_transition = (
                new_status == "down" and old_status != "down"
            ) or (
                old_status == "down" and new_status == "up"
            )
            if is_incident_transition:
'''
if source.count(old) != 1:
    raise SystemExit("Expected transition condition not found exactly once")

path.write_text(source.replace(old, new), encoding="utf-8")

path = Path("app/cli/dependency_monitor.py")
source = path.read_text(encoding="utf-8")

source = source.replace(
    "from app.services.dependency_monitor import get_dependency_status\n",
    "from app.services.dependency_monitor import get_dependency_status\n"
    "from app.services.dependency_history import record_dependency_check\n"
    "from pathlib import Path\n",
)

needle = '''def run_monitor() -> dict:
    return asyncio.run(get_dependency_status())


'''
replacement = '''def run_monitor() -> dict:
    return asyncio.run(get_dependency_status())


def run_monitor_with_history(db_path: Path) -> dict:
    """Run checks and persist them only to the explicitly supplied DB."""
    result = run_monitor()
    dependencies = result.get("dependencies")

    if not isinstance(dependencies, dict):
        raise TypeError("Invalid dependency result")

    history_result = record_dependency_check(db_path, dependencies)
    return {
        **result,
        "history": history_result,
    }


'''
if source.count(needle) != 1:
    raise SystemExit("Expected run_monitor function not found exactly once")

path.write_text(source.replace(needle, replacement), encoding="utf-8")
PY

cat > tests/test_dependency_monitor_history_integration.py <<'PY'
import sqlite3
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from app.cli import dependency_monitor
from app.services.dependency_history import initialize_dependency_history


class TestDependencyMonitorHistoryIntegration(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="aidm-monitor-integration-"
        )
        self.db_path = Path(self.temp_dir.name) / "monitor.db"
        initialize_dependency_history(self.db_path)

        with sqlite3.connect(self.db_path) as conn:
            conn.execute("""
                CREATE TABLE audit_logs (
                    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    occurred_at TEXT NOT NULL,
                    actor TEXT NOT NULL,
                    action TEXT NOT NULL,
                    target_type TEXT NOT NULL,
                    target_id TEXT NOT NULL
                )
            """)

        self.healthy = {
            "database": {
                "status": "ok", "code": "ready", "latency_ms": 2
            },
            "ollama": {
                "status": "ok", "code": "reachable", "latency_ms": 3
            },
            "wazuh_relay": {
                "status": "ok", "code": "reachable", "latency_ms": 4
            },
        }
        self.failed = {
            **self.healthy,
            "ollama": {
                "status": "unavailable",
                "code": "timeout",
                "latency_ms": 3000,
            },
        }

    def tearDown(self):
        self.temp_dir.cleanup()

    def run_with(self, dependencies):
        with patch.object(
            dependency_monitor,
            "run_monitor",
            return_value={
                "status": (
                    "ok"
                    if all(x["status"] == "ok" for x in dependencies.values())
                    else "degraded"
                ),
                "dependencies": dependencies,
            },
        ):
            return dependency_monitor.run_monitor_with_history(
                self.db_path
            )

    def test_monitor_result_is_saved(self):
        result = self.run_with(self.healthy)
        self.assertEqual(result["status"], "ok")
        self.assertEqual(
            len(result["history"]["transitions"]), 0
        )
        with sqlite3.connect(self.db_path) as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM dependency_monitor_history"
            ).fetchone()[0]
        self.assertEqual(count, 3)

    def test_consecutive_failures_and_recovery_are_recorded(self):
        self.run_with(self.healthy)
        self.run_with(self.failed)
        down = self.run_with(self.failed)
        self.assertEqual(
            down["history"]["transitions"],
            [{"dependency": "ollama", "from": "up", "to": "down"}],
        )

        recovered = self.run_with(self.healthy)
        self.assertEqual(
            recovered["history"]["transitions"],
            [{"dependency": "ollama", "from": "down", "to": "up"}],
        )

        with sqlite3.connect(self.db_path) as conn:
            audit_count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs"
            ).fetchone()[0]
            history_count = conn.execute(
                "SELECT COUNT(*) FROM dependency_monitor_history"
            ).fetchone()[0]
        self.assertEqual(audit_count, 2)
        self.assertEqual(history_count, 12)

    def test_initial_repeated_failure_is_audited(self):
        self.run_with(self.failed)
        result = self.run_with(self.failed)
        self.assertEqual(
            result["history"]["transitions"],
            [{"dependency": "ollama", "from": "unknown", "to": "down"}],
        )
        with sqlite3.connect(self.db_path) as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs"
            ).fetchone()[0]
        self.assertEqual(count, 1)


if __name__ == "__main__":
    unittest.main()
PY

echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/dependency_history.py \
  app/cli/dependency_monitor.py \
  tests/test_dependency_monitor_history_integration.py

echo
echo "===== HISTORY INTEGRATION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor_history_integration -v

echo
echo "===== EXISTING MONITOR REGRESSION TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor \
  tests.test_dependency_monitor_cli \
  tests.test_dependency_history \
  tests.test_dependency_history_api -v
