# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 3: Keeping History from the Monitoring CLI
# Section: 3.2 Adding --history-db
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/dependency_monitor.py")
source = path.read_text(encoding="utf-8")
source = source.replace(
    '"""Read-only external dependency monitoring CLI."""',
    '"""External dependency monitoring CLI with opt-in history persistence."""',
)
path.write_text(source, encoding="utf-8")

path = Path("tests/test_dependency_monitor_cli.py")
source = path.read_text(encoding="utf-8")

if "test_history_db_option_uses_history_path" in source:
    raise SystemExit("History CLI tests already exist; refusing duplicate insertion")

insert = '''
    @patch("app.cli.dependency_monitor.run_monitor")
    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_history_db_option_uses_history_path(
        self, history_monitor, monitor
    ):
        from pathlib import Path

        history_monitor.return_value = self.healthy
        self.assertEqual(
            dependency_monitor.main(["--history-db", "/tmp/test-history.db"]),
            0,
        )
        history_monitor.assert_called_once_with(
            Path("/tmp/test-history.db")
        )
        monitor.assert_not_called()

    @patch("app.cli.dependency_monitor.run_monitor")
    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_default_mode_does_not_write_history(
        self, history_monitor, monitor
    ):
        monitor.return_value = self.healthy
        self.assertEqual(dependency_monitor.main([]), 0)
        monitor.assert_called_once_with()
        history_monitor.assert_not_called()

    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_history_write_failure_returns_one(self, history_monitor):
        history_monitor.side_effect = RuntimeError("database failure")
        self.assertEqual(
            dependency_monitor.main(["--history-db", "/tmp/test-history.db"]),
            1,
        )
'''

marker = '\n\nif __name__ == "__main__":'
if source.count(marker) != 1:
    raise SystemExit("Test insertion point not found exactly once")

path.write_text(source.replace(marker, insert + marker), encoding="utf-8")
PY

echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/cli/dependency_monitor.py \
  tests/test_dependency_monitor_cli.py

echo
echo "===== CLI TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor_cli -v

echo
echo "===== TEST COUNT ====="
grep -c '    def test_' tests/test_dependency_monitor_cli.py
