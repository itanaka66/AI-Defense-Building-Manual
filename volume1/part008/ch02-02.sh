# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 2: Checking the Current State of the Targets
# Section: 2.2 Checking the Ports
# Run on: LXC 105 lxc-grafana (root)
# Script 2 of chapter 2 in this part

python3 - <<'PY'
import socket

targets = {
    "pve": "192.168.0.240",
    "security-core": "192.168.0.220",
    "postgresql": "192.168.0.151",
    "prometheus": "192.168.0.197",
    "grafana": "192.168.0.199",
}

ports = {
    "node_exporter": 9100,
    "postgres_exporter": 9187,
    "prometheus": 9090,
    "grafana": 3000,
}

for name, ip in targets.items():
    print(f"\n=== {name} ({ip}) ===")
    for service, port in ports.items():
        try:
            with socket.create_connection((ip, port), timeout=2):
                result = "OPEN"
        except OSError:
            result = "CLOSED/UNREACHABLE"
        print(f"{service:20} {ip}:{port:<5} {result}")
PY
