# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 91 — Chapter 5: Creating the Outbox in the Production DB
# Section: 5.3 Adding the Option to the Monitoring Service
# Run on: VM 230
# Script 5 of chapter 5 in this part

set -euo pipefail

CONF=/etc/systemd/system/ai-defense-dependency-monitor.service.d/20-history-write.conf
STAMP=$(date +%Y%m%d-%H%M%S)
BACKUP="${CONF}.pre-enqueue-${STAMP}"

echo "===== BACKUP DROP-IN ====="
cp -a "$CONF" "$BACKUP"
echo "BACKUP=$BACKUP"

echo
echo "===== UPDATE EXECSTART ====="
/opt/ai-defense-manager/venv/bin/python - "$CONF" <<'PY'
import sys
from pathlib import Path

path = Path(sys.argv[1])
text = path.read_text()

old = (
    "ExecStart=/opt/ai-defense-manager/venv/bin/python "
    "-m app.cli.dependency_monitor "
    "--history-db /opt/ai-defense-manager/data/ai-defense.db"
)
new = old + " --enqueue-notifications"

if text.count(old) != 1:
    raise SystemExit("ABORT: expected ExecStart line not found exactly once")
if "--enqueue-notifications" in text:
    raise SystemExit("ABORT: option already exists")

path.write_text(text.replace(old, new))
print("DROP_IN_UPDATED=YES")
PY

echo
echo "===== SYSTEMD DAEMON RELOAD ====="
systemctl daemon-reload

echo
echo "===== VERIFY EFFECTIVE EXECSTART ====="
systemctl show ai-defense-dependency-monitor.service -p ExecStart --no-pager

echo
echo "===== VERIFY TIMER PRESERVED ====="
systemctl is-active ai-defense-dependency-monitor.timer
systemctl is-enabled ai-defense-dependency-monitor.timer

echo
echo "===== VERIFY DROP-IN ====="
cat "$CONF"
