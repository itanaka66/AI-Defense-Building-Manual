# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 4: Adding the Notification Option to the Monitoring CLI
# Section: 4.2 Adding --enqueue-notifications
# Run on: VM 230
# Script 7 of chapter 4 in this part

cd /opt/ai-defense-manager

python3 - <<'PY'
from pathlib import Path

p = Path("app/cli/dependency_monitor.py")
s = p.read_text()

old = '''            result = run_monitor_with_history(
                args.history_db,
                enqueue_notifications=args.enqueue_notifications,
            )'''
new = '''            if args.enqueue_notifications:
                result = run_monitor_with_history(
                    args.history_db,
                    enqueue_notifications=True,
                )
            else:
                result = run_monitor_with_history(args.history_db)'''

if old not in s:
    raise SystemExit("CLI_TARGET_NOT_FOUND")
p.write_text(s.replace(old, new))

p = Path("tests/test_dependency_monitor_cli.py")
s = p.read_text()

marker = '''    @patch("app.cli.dependency_monitor.run_monitor")
    @patch("app.cli.dependency_monitor.run_monitor_with_history")
    def test_default_mode_does_not_write_history('''

test = '''    @patch("app.cli.dependency_monitor.run_monitor")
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
if marker not in s:
    raise SystemExit("TEST_INSERT_MARKER_NOT_FOUND")
p.write_text(s.replace(marker, test + marker))

print("CLI_COMPATIBILITY_FIX=APPLIED")
print("OPT_IN_TEST=ADDED")
PY

echo
echo "===== CLI TESTS ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor_cli -v

echo
echo "===== HISTORY INTEGRATION TEST ====="
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_dependency_monitor_history_integration -v
