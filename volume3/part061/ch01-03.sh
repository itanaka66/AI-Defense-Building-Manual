# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 1: Do Secrets Remain in the Logs?
# Section: 1.3 The Journal
# Run on: VM 230
# Script 3 of chapter 1 in this part

echo "===== VM230: JOURNAL SECRET AND RETENTION AUDIT ====="

echo
echo "--- 1. Journald token-like pattern count ---"
journalctl --no-pager -o cat 2>/dev/null |
  grep -Eic \
  'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
  || true

echo
echo "--- 2. Known test marker count ---"
journalctl --no-pager -o cat 2>/dev/null |
  grep -Fic 'VALIDATION_SECRET_MARKER' || true

echo
echo "--- 3. Journald disk usage ---"
journalctl --disk-usage

echo
echo "--- 4. Effective journald storage limits ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|SystemMaxFiles|RuntimeMaxUse|RuntimeKeepFree|RuntimeMaxFileSize|RuntimeMaxFiles|MaxRetentionSec|MaxFileSec|RateLimitIntervalSec|RateLimitBurst)[[:space:]]*=' \
  || true

echo
echo "--- 5. Journal filesystem capacity ---"
df -h /var/log/journal

echo
echo "JOURNAL_CONTENT_DISPLAYED=NO"
echo "LOGS_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
