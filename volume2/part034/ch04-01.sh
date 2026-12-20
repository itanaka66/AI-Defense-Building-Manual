# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 4: Changing It to Look at PID Files
# Section: 4.1 Replacing the Function
# Run on: VM 220
# Script 1 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/usr/local/sbin/wazuh-platform-metrics.py")
source = path.read_text()

start = source.index("def manager_status():")
end = source.index("def endpoint_status(", start)

replacement = '''def manager_status():
    statuses = {}

    for daemon in REQUIRED_DAEMONS:
        running = False
        pid_files = sorted(
            Path("/var/ossec/var/run").glob(f"{daemon}-*.pid")
        )

        for pid_file in pid_files:
            try:
                pid = int(pid_file.read_text().strip())
                if pid > 1:
                    os.kill(pid, 0)
                    running = True
                    break
            except (ValueError, OSError):
                continue

        statuses[daemon] = int(running)

    manager_up = int(all(statuses.values()))
    return manager_up, statuses

'''

path.write_text(source[:start] + replacement + source[end:])
print("REPLACEMENT=SUCCESS")
PY

echo "===== SYNTAX CHECK ====="
python3 -m py_compile /usr/local/sbin/wazuh-platform-metrics.py
echo "SYNTAX_EXIT=$?"

echo "===== UPDATED FUNCTION ====="
sed -n '35,75p' /usr/local/sbin/wazuh-platform-metrics.py
