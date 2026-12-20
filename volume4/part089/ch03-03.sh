# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 89 — Chapter 3: Fixing Postfix
# Section: 3.2 Fixing Postfix's Start Order
# Run on: Postfix server
# Script 3 of chapter 3 in this part

set -e

echo "===== CREATE SYSTEMD OVERRIDE ====="
mkdir -p /etc/systemd/system/postfix.service.d

cat > /etc/systemd/system/postfix.service.d/network.conf <<'EOF'
[Unit]
Wants=networking.service
After=networking.service
EOF

echo
echo "===== RELOAD SYSTEMD ====="
systemctl daemon-reload

echo
echo "===== START POSTFIX ====="
systemctl start postfix

echo
echo "===== POSTFIX STATUS ====="
systemctl status postfix --no-pager -l | head -25

echo
echo "===== SMTP LISTENERS ====="
ss -lntp | grep -E ':(25|465|587)\b' || true

echo
echo "===== SERVICE STATE ====="
systemctl is-active postfix
