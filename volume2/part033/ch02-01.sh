# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 2: A Script That Writes Out the Numbers
# Section: 2.2 Creating the Script
# Run on: VM 220
# Script 1 of chapter 2 in this part

cat > /usr/local/sbin/wazuh-collector-metrics.py <<'PY'
#!/usr/bin/python3
import json
import os
import subprocess
import tempfile
import time
from pathlib import Path

STATE = Path("/var/lib/wazuh-collector/state.json")
ALERTS = Path("/var/ossec/logs/alerts/alerts.json")
OUTPUT_DIR = Path("/var/lib/prometheus/node-exporter")
OUTPUT = OUTPUT_DIR / "wazuh_collector.prom"

def systemd_status():
    result = subprocess.run(
        [
            "/usr/bin/systemctl", "show", "wazuh-collector.service",
            "-p", "ActiveState", "-p", "SubState", "-p", "NRestarts",
        ],
        capture_output=True, text=True, timeout=5, check=True
    )
    values = {}
    for line in result.stdout.splitlines():
        if "=" in line:
            key, value = line.split("=", 1)
            values[key] = value

    active = int(
        values.get("ActiveState") == "active"
        and values.get("SubState") == "running"
    )
    restarts = int(values["NRestarts"])
    return active, restarts

def build_metrics():
    service_up, restarts = systemd_status()

    state_valid = 0
    inode_match = 0
    unread_bytes = -1
    state_mtime = 0

    try:
        with STATE.open("r", encoding="utf-8") as handle:
            state = json.load(handle)

        if (
            isinstance(state, dict)
            and set(state) == {"inode", "offset"}
            and isinstance(state["inode"], int)
            and not isinstance(state["inode"], bool)
            and state["inode"] > 0
            and isinstance(state["offset"], int)
            and not isinstance(state["offset"], bool)
            and state["offset"] >= 0
        ):
            state_valid = 1
            state_mtime = STATE.stat().st_mtime
            alert_stat = ALERTS.stat()

            if state["inode"] == alert_stat.st_ino:
                inode_match = 1
                if state["offset"] <= alert_stat.st_size:
                    unread_bytes = alert_stat.st_size - state["offset"]
                else:
                    state_valid = 0
                    inode_match = 0
                    unread_bytes = -1
    except (OSError, ValueError, TypeError, KeyError):
        pass

    lines = [
        "# HELP wazuh_collector_service_up Collector service running state.",
        "# TYPE wazuh_collector_service_up gauge",
        f"wazuh_collector_service_up {service_up}",
        "# HELP wazuh_collector_restarts_total systemd collector restart count.",
        "# TYPE wazuh_collector_restarts_total gauge",
        f"wazuh_collector_restarts_total {restarts}",
        "# HELP wazuh_collector_state_valid Collector state file validity.",
        "# TYPE wazuh_collector_state_valid gauge",
        f"wazuh_collector_state_valid {state_valid}",
        "# HELP wazuh_collector_inode_match State inode matches current alert file.",
        "# TYPE wazuh_collector_inode_match gauge",
        f"wazuh_collector_inode_match {inode_match}",
        "# HELP wazuh_collector_unread_bytes Unread bytes; -1 means unavailable.",
        "# TYPE wazuh_collector_unread_bytes gauge",
        f"wazuh_collector_unread_bytes {unread_bytes}",
        "# HELP wazuh_collector_state_mtime_seconds State file modification time.",
        "# TYPE wazuh_collector_state_mtime_seconds gauge",
        f"wazuh_collector_state_mtime_seconds {state_mtime}",
    ]
    return "\n".join(lines) + "\n"

def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    content = build_metrics()
    fd, temporary = tempfile.mkstemp(
        prefix=".wazuh_collector.", suffix=".tmp", dir=OUTPUT_DIR
    )
    try:
        os.fchmod(fd, 0o644)
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            handle.write(content)
            handle.flush()
            os.fsync(handle.fileno())
        os.replace(temporary, OUTPUT)
        directory_fd = os.open(OUTPUT_DIR, os.O_RDONLY | os.O_DIRECTORY)
        try:
            os.fsync(directory_fd)
        finally:
            os.close(directory_fd)
    except Exception:
        try:
            os.unlink(temporary)
        except FileNotFoundError:
            pass
        try:
            OUTPUT.unlink()
        except FileNotFoundError:
            pass
        raise

if __name__ == "__main__":
    main()
PY
chmod 0755 /usr/local/sbin/wazuh-collector-metrics.py
python3 -m py_compile /usr/local/sbin/wazuh-collector-metrics.py
echo "SCRIPT_SYNTAX_EXIT=$?"
stat -c '%A %U:%G %n' /usr/local/sbin/wazuh-collector-metrics.py
