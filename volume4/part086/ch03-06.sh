# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 3: Fixing the Failure in Monitoring the DB
# Section: 3.3 Adding the Settings
# Run on: VM 230
# Script 6 of chapter 3 in this part

set -eu

DROPIN_DIR=/etc/systemd/system/ai-defense-dependency-monitor.service.d
DROPIN_FILE="$DROPIN_DIR/10-sqlite-wal.conf"

echo "===== APPLY DEPENDENCY MONITOR SANDBOX CONFIG ====="

if [ -e "$DROPIN_FILE" ]; then
    echo "ABORT: drop-in already exists; refusing to overwrite"
    exit 1
fi

install -d -m 755 "$DROPIN_DIR"

cat > "$DROPIN_FILE" <<'EOF'
[Service]
ReadWritePaths=/opt/ai-defense-manager/data
ReadOnlyPaths=/opt/ai-defense-manager/data/ai-defense.db
EOF

chmod 644 "$DROPIN_FILE"

systemctl daemon-reload

echo
echo "===== EFFECTIVE SANDBOX SETTINGS ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ReadWritePaths -p ReadOnlyPaths -p ProtectSystem

echo
echo "===== DROP-IN CONTENT ====="
cat "$DROPIN_FILE"

echo
echo "===== TIMER STATUS ====="
systemctl is-active ai-defense-dependency-monitor.timer

echo
echo "===== CONFIGURATION APPLIED ====="
