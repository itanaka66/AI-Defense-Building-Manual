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
