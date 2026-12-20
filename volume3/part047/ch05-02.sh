# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 5: Preparing Before the Change
# Section: 5.2 Free Space and Target Files
# Run on: VM 230
# Script 2 of chapter 5 in this part

echo "===== PRE-IMPLEMENTATION SAFETY INVENTORY ====="

echo "--- Project filesystem ---"
df -h /opt/ai-defense-manager /var/backups

echo
echo "--- Target file metadata ---"
for f in \
  /opt/ai-defense-manager/app/services/wazuh_relay.py \
  /opt/ai-defense-manager/app/services/event_sanitizer.py \
  /opt/ai-defense-manager/app/services/ai_analysis.py \
  /opt/ai-defense-manager/app/schemas/security_event.py \
  /opt/ai-defense-manager/app/api/wazuh.py
do
  if [ -f "$f" ]; then
    stat -c 'FILE=%n SIZE=%s MODE=%a OWNER=%U:%G MTIME=%y' "$f"
    sha256sum "$f"
  else
    echo "MISSING=$f"
  fi
done

echo
echo "--- Existing backup directories ---"
for d in /var/backups/ai-defense-manager /opt/ai-defense-manager/backups; do
  if [ -d "$d" ]; then
    stat -c 'DIRECTORY=%n MODE=%a OWNER=%U:%G' "$d"
  else
    echo "NOT_FOUND=$d"
  fi
done

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service
