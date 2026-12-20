# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 2: Setting Up Postfix Authentication
# Section: 2.1 The Current Settings
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== SMTP ENVIRONMENT CONFIGURATION ====="
for key in AIDM_SMTP_ENABLED AIDM_SMTP_HOST AIDM_SMTP_PORT \
           AIDM_SMTP_USERNAME AIDM_SMTP_PASSWORD \
           AIDM_SMTP_FROM AIDM_SMTP_TO AIDM_SMTP_TIMEOUT_SECONDS; do
    if printenv "$key" >/dev/null 2>&1; then
        case "$key" in
            AIDM_SMTP_PASSWORD|AIDM_SMTP_USERNAME)
                [ -n "$(printenv "$key")" ] && value="SET" || value="EMPTY"
                ;;
            *)
                value="$(printenv "$key")"
                ;;
        esac
        printf '%s=%s\n' "$key" "$value"
    else
        printf '%s=UNSET\n' "$key"
    fi
done

echo
echo "===== SMTP CREDENTIAL DIRECTORY METADATA ====="
if [ -d /etc/ai-defense-manager/credentials ]; then
    stat -c 'directory=%n owner=%U group=%G mode=%a' \
      /etc/ai-defense-manager/credentials
fi

echo
echo "===== POSTFIX TCP CHECK ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import socket
host, port = "192.168.0.155", 587
try:
    with socket.create_connection((host, port), timeout=4):
        print(f"{host}:{port} TCP=AVAILABLE")
except OSError as exc:
    print(f"{host}:{port} TCP=UNAVAILABLE ({type(exc).__name__})")
PY
