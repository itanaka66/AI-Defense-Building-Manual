# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 3: Keeping History from the Monitoring CLI
# Section: 3.2 Adding --history-db
# Run on: VM 230
# Script 3 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/dependency_monitor.py")
source = path.read_text(encoding="utf-8")

old = '''    parser.add_argument(
        "'''
if old in source:
    raise SystemExit("Unexpected existing positional argument")

old = '''    parser.parse_args(argv)

    try:
        result = run_monitor()
'''
new = '''    parser.add_argument(
        "--history-db",
        type=Path,
        default=None,
        help="Explicit SQLite database path for dependency history writes",
    )
    args = parser.parse_args(argv)

    try:
        if args.history_db is not None:
            result = run_monitor_with_history(args.history_db)
        else:
            result = run_monitor()
'''
if source.count(old) != 1:
    raise SystemExit("CLI parse/run block not found exactly once")

path.write_text(source.replace(old, new), encoding="utf-8")

path = Path("tests/test_dependency_monitor_cli.py")
source = path.read_text(encoding="utf-8")

insert = '''
    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    @patch("app.cli.dependency_monitor.run_monitor")
    def test_history_db_option_uses_history_path(
        self, monitor, history_monitor
    ):
        monitor.return_value = self.healthy
        history_monitor.return_value = self.healthy
        self.assertEqual(
            dependency_monitor.main(["--history-db", "/tmp/test-history.db"]),
            0,
        )
        history_monitor.assert_called_once()
        monitor.assert_not_called()

    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    @patch("app.cli.dependency_monitor.run_monitor")
    def test_default_mode_does_not_write_history(
        self, monitor, history_monitor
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
marker = '\\n\\nif __name__ == "__main__":'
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
echo "===== DEFAULT COMMAND HELP ====="
/opt/ai-defense-manager/venv/bin/python -m app.cli.dependency_monitor --help

echo
echo "===== SYSTEMD COMMAND (READ ONLY) ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ExecStart --no-pager
