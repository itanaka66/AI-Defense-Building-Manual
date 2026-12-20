# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 1: Do Secrets Remain in the Logs?
# Section: 1.1 The Current syslog and auth.log
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== VM230: SECRET DISCLOSURE LOG AUDIT ====="

echo
echo "--- 1. Token-like patterns (counts only) ---"
for f in /var/log/syslog /var/log/auth.log; do
  [ -f "$f" ] || continue
  printf '%s: ' "$f"
  grep -Eic \
    'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
    "$f" 2>/dev/null || true
done

echo
echo "--- 2. Known test marker check (counts only) ---"
for f in /var/log/syslog /var/log/auth.log; do
  [ -f "$f" ] || continue
  printf '%s: ' "$f"
  grep -Fic 'VALIDATION_SECRET_MARKER' "$f" 2>/dev/null || true
done

echo
echo "--- 3. AI Defense application log entries (counts only) ---"
for f in /var/log/syslog /var/log/auth.log; do
  [ -f "$f" ] || continue
  printf '%s: ' "$f"
  grep -Eic 'ai-defense-manager|uvicorn|fastapi' "$f" 2>/dev/null || true
done

echo
echo "LOG_CONTENT_DISPLAYED=NO"
echo "LOGS_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
