# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 87 — Chapter 4: Putting It into Production
# Section: 4.3 Keeping History from the Timer
# Run on: VM 230
# Script 5 of chapter 4 in this part

set -e

DROPIN_DIR=/etc/systemd/system/ai-defense-dependency-monitor.service.d
DROPIN_FILE="$DROPIN_DIR/20-history-write.conf"

mkdir -p "$DROPIN_DIR"

cat > "$DROPIN_FILE" <<'EOF'
[Service]
ExecStart=
ExecStart=/opt/ai-defense-manager/venv/bin/python -m app.cli.dependency_monitor --history-db /opt/ai-defense-manager/data/ai-defense.db
ReadOnlyPaths=
ReadWritePaths=/opt/ai-defense-manager/data
EOF

systemctl daemon-reload

echo "===== EFFECTIVE MONITOR SERVICE ====="
systemctl show ai-defense-dependency-monitor.service \
  -p ExecStart -p ReadWritePaths -p ReadOnlyPaths --no-pager

echo
echo "===== TIMER STATUS ====="
systemctl is-active ai-defense-dependency-monitor.timer
systemctl list-timers ai-defense-dependency-monitor.timer --no-pager

echo
echo "===== DROP-IN CONTENT ====="
cat "$DROPIN_FILE"
