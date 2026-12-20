# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 4: Adding the Notification Option to the Monitoring CLI
# Section: 4.2 Adding --enqueue-notifications
# Run on: VM 230
# Script 6 of chapter 4 in this part

cd /opt/ai-defense-manager

python3 - <<'PY'
from pathlib import Path

p = Path("app/cli/dependency_monitor.py")
s = p.read_text()

s = s.replace(
    "def run_monitor_with_history(db_path: Path) -> dict:",
    "def run_monitor_with_history(\n"
    "    db_path: Path, enqueue_notifications: bool = False\n"
    ") -> dict:"
)
s = s.replace(
    "history_result = record_dependency_check(db_path, dependencies)",
    "history_result = record_dependency_check(\n"
    "        db_path,\n"
    "        dependencies,\n"
    "        enqueue_notifications=enqueue_notifications,\n"
    "    )"
)
s = s.replace(
    '    args = parser.parse_args(argv)\n',
    '    parser.add_argument(\n'
    '        "--enqueue-notifications",\n'
    '        action="store_true",\n'
    '        help="Enqueue incident transitions in the notification outbox",\n'
    '    )\n'
    '    args = parser.parse_args(argv)\n'
)
s = s.replace(
    "result = run_monitor_with_history(args.history_db)",
    "result = run_monitor_with_history(\n"
    "                args.history_db,\n"
    "                enqueue_notifications=args.enqueue_notifications,\n"
    "            )"
)

p.write_text(s)

p = Path("tests/test_dependency_monitor_cli.py")
s = p.read_text()

s = s.replace(
    "        history_monitor.assert_called_once_with(\n"
    "            Path(\"/tmp/test-history.db\")\n"
    "        )",
    "        history_monitor.assert_called_once_with(\n"
    "            Path(\"/tmp/test-history.db\"),\n"
    "            enqueue_notifications=False,\n"
    "        )"
)

insert = '''
    @patch("app.cli.dependency_monitor.run_monitor")
    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_enqueue_notifications_option_is_opt_in(
        self, history_monitor, monitor
    ):
        from pathlib import Path

        history_monitor.return_value = self.healthy
        self.assertEqual(
            dependency_monitor.main([
                "--history-db",
                "/tmp/test-history.db",
                "--enqueue-notifications",
            ]),
            0,
        )
        history_monitor.assert_called_once_with(
            Path("/tmp/test-history.db"),
            enqueue_notifications=True,
        )
        monitor.assert_not_called()

'''
marker = '    @patch("app.cli.dependency_monitor.run_monitor")\\n    @patch("app.cli.dependency_monitor.run_monitor_with_history")\\n    def test_default_mode_does_not_write_history('
if marker not in s:
    raise SystemExit("TEST_INSERT_MARKER_NOT_FOUND")
s = s.replace(marker, insert + marker)

p.write_text(s)
print("CLI_AND_TEST_FILES_UPDATED")
PY

echo
echo "===== CHANGED CLI ====="
sed -n '1,115p' app/cli/dependency_monitor.py

echo
echo "===== RUN CLI TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest tests.test_dependency_monitor_cli -v
