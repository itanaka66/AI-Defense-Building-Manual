# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 56 — Chapter 1: API Authentication and Paths to the API
# Section: 1.2 Paths to the API
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API INGRESS AND LOCAL CALLER AUDIT ====="

echo
echo "--- 1. All listening TCP sockets ---"
ss -lntp

echo
echo "--- 2. Current connections to API port ---"
ss -tnp | grep -E '(:8000[[:space:]]|:8000$)' || true

echo
echo "--- 3. Local references to AI Defense API ---"
for DIR in \
    /etc/systemd/system \
    /etc/nginx \
    /etc/apache2 \
    /etc/caddy \
    /etc/cloudflared \
    /opt
do
    if [ -d "$DIR" ]; then
        echo "### $DIR"
        grep -RIlE \
            '127\.0\.0\.1:8000|localhost:8000|ai-defense-manager:8000' \
            "$DIR" \
            --exclude='*.pyc' \
            --exclude-dir=venv \
            --exclude-dir=.git \
            --exclude-dir=__pycache__ \
            2>/dev/null | head -80
    fi
done

echo
echo "--- 4. Proxy service status ---"
for SERVICE in nginx apache2 caddy cloudflared; do
    if systemctl list-unit-files "${SERVICE}.service" --no-legend 2>/dev/null | grep -q "${SERVICE}.service"; then
        printf '%s: ' "$SERVICE"
        systemctl is-active "${SERVICE}.service" 2>/dev/null || true
    fi
done

echo
echo "--- 5. Local user accounts with interactive shells ---"
awk -F: '
    $7 ~ /(bash|sh|zsh)$/ {
        print "USER=" $1, "UID=" $3, "SHELL=" $7
    }
' /etc/passwd

echo
echo "--- 6. AI Defense service identity and permissions ---"
systemctl show ai-defense-manager.service \
    -p User -p Group -p MainPID -p ProtectSystem \
    -p ProtectHome -p NoNewPrivileges

namei -l /opt/ai-defense-manager/app/main.py
namei -l /opt/ai-defense-manager/data/ai-defense.db

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CREDENTIALS_READ=NO"
echo "DATABASE_ACCESSED=NO"
