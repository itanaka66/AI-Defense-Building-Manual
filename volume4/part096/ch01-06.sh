# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 1: Investigating What Needs Separating
# Section: 1.2 Processing at Startup and External Connections
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== SAFE SETTINGS DEFAULTS ====="
sed -n '1,180p' app/core/config.py \
  | sed -E 's/(password|token|secret|key)([[:space:]]*:[^=]*=[[:space:]]*).*/\1\2[REDACTED]/I'

echo
echo "===== AUXILIARY SYSTEMD UNIT FILES ====="
for unit in \
  ai-defense-notification-worker.service \
  ai-defense-dependency-monitor.service \
  ai-defense-execution-timeout.service; do
  echo "--- $unit ---"
  systemctl cat "$unit" 2>/dev/null \
    | sed -E 's/(PASSWORD|TOKEN|SECRET|API_KEY)=.*/\1=[REDACTED]/I'
done

echo
echo "===== RELATED TIMERS ====="
systemctl list-timers --all --no-pager \
  | grep -Ei 'ai-defense|notification|dependency|execution' || true
