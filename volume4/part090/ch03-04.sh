# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 3: VM 230 Settings and Connection Checks
# Section: 3.2 Name Resolution and TLS
# Run on: VM 230
# Script 4 of chapter 3 in this part

echo "===== SMTP RELAY DNS ====="
getent ahostsv4 smtp-relay.easywrider.com || true

echo
echo "===== SMTP PORT CONNECTIVITY ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import socket

for host in ("192.168.0.155", "smtp-relay.easywrider.com"):
    try:
        with socket.create_connection((host, 587), timeout=5):
            print(f"{host}:587 TCP=AVAILABLE")
    except Exception as exc:
        print(f"{host}:587 TCP=FAILED ({type(exc).__name__})")
PY
