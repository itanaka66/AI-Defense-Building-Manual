# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 2: A Script That Writes Out the Wazuh Platform's Numbers
# Section: 2.1 Creating the Script
# Run on: VM 220
# Script 1 of chapter 2 in this part

cat > /usr/local/sbin/wazuh-platform-metrics.py <<'PY'
#!/usr/bin/python3
import os
import re
import subprocess
import tempfile
from pathlib import Path

OUTPUT_DIR = Path("/var/lib/prometheus/node-exporter")
OUTPUT = OUTPUT_DIR / "wazuh_platform.prom"

REQUIRED_DAEMONS = [
    "wazuh-analysisd",
    "wazuh-remoted",
    "wazuh-syscheckd",
    "wazuh-logcollector",
    "wazuh-modulesd",
    "wazuh-db",
    "wazuh-execd",
    "wazuh-monitord",
    "wazuh-authd",
]

ENDPOINTS = {
    "indexer": {
        "url": "https://127.0.0.1:9200/",
        "expected": {200, 401, 403},
    },
    "dashboard": {
        "url": "https://127.0.0.1:443/",
        "expected": {200, 301, 302, 303, 307, 308},
    },
    "api": {
        "url": "https://127.0.0.1:55000/",
        "expected": {200, 401, 403},
    },
}

def manager_status():
    result = subprocess.run(
        ["/var/ossec/bin/wazuh-control", "status"],
        capture_output=True,
        text=True,
        timeout=10,
        check=False,
    )

    statuses = {}
    for line in result.stdout.splitlines():
        match = re.fullmatch(
            r"(wazuh-[A-Za-z0-9_-]+) is (running|not running)\.\.\.",
            line.strip(),
        )
        if match:
            statuses[match.group(1)] = int(match.group(2) == "running")

    daemon_values = {
        daemon: statuses.get(daemon, 0)
        for daemon in REQUIRED_DAEMONS
    }
    manager_up = int(all(daemon_values.values()))
    return manager_up, daemon_values

def endpoint_status(name, config):
    result = subprocess.run(
        [
            "/usr/bin/curl",
            "--silent",
            "--show-error",
            "--output", "/dev/null",
            "--write-out", "%{http_code}",
            "--insecure",
            "--connect-timeout", "3",
            "--max-time", "5",
            config["url"],
        ],
        capture_output=True,
        text=True,
        timeout=7,
        check=False,
    )

    raw = result.stdout.strip()
    try:
        code = int(raw)
    except (ValueError, TypeError):
        code = 0

    up = int(result.returncode == 0 and code in config["expected"])
    return up, code

def build_metrics():
    manager_up, daemon_values = manager_status()

    lines = [
        "# HELP wazuh_manager_up All required Wazuh Manager daemons are running.",
        "# TYPE wazuh_manager_up gauge",
        f"wazuh_manager_up {manager_up}",
        "# HELP wazuh_manager_daemon_up Required Wazuh Manager daemon state.",
        "# TYPE wazuh_manager_daemon_up gauge",
    ]

    for daemon, value in daemon_values.items():
        lines.append(
            f'wazuh_manager_daemon_up{{daemon="{daemon}"}} {value}'
        )

    for name, config in ENDPOINTS.items():
        up, code = endpoint_status(name, config)
        lines.extend([
            f"# HELP wazuh_{name}_up Endpoint returned an expected HTTP status.",
            f"# TYPE wazuh_{name}_up gauge",
            f"wazuh_{name}_up {up}",
            f"# HELP wazuh_{name}_http_status HTTP status code; zero means no response.",
            f"# TYPE wazuh_{name}_http_status gauge",
            f"wazuh_{name}_http_status {code}",
        ])

    return "\n".join(lines) + "\n"

def main():
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    content = build_metrics()
    fd, temporary = tempfile.mkstemp(
        prefix=".wazuh_platform.", suffix=".tmp", dir=OUTPUT_DIR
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

chmod 0755 /usr/local/sbin/wazuh-platform-metrics.py

echo "===== PYTHON SYNTAX CHECK ====="
python3 -m py_compile /usr/local/sbin/wazuh-platform-metrics.py
echo "SYNTAX_EXIT=$?"

echo "===== SCRIPT PERMISSIONS ====="
stat -c '%A %U:%G %n' /usr/local/sbin/wazuh-platform-metrics.py
