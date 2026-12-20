# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 1: Do Secrets Remain in the Logs?
# Section: 1.2 Rotated Logs
# Run on: VM 230
# Script 2 of chapter 1 in this part

echo "===== VM230: ROTATED LOG SECRET DISCLOSURE AUDIT ====="

echo
echo "--- 1. Current and rotated log files ---"

find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) \
  -printf '%f\n' | sort

echo
echo "--- 2. Token-like pattern counts ---"

find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) -print0 |
while IFS= read -r -d '' f; do
  case "$f" in
    *.gz) count=$(zgrep -Eic \
      'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
      "$f" 2>/dev/null || true) ;;
    *) count=$(grep -Eic \
      'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
      "$f" 2>/dev/null || true) ;;
  esac
  printf '%s: %s\n' "$(basename "$f")" "${count:-0}"
done

echo
echo "--- 3. Known test marker counts ---"

find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) -print0 |
while IFS= read -r -d '' f; do
  case "$f" in
    *.gz) count=$(zgrep -Fic 'VALIDATION_SECRET_MARKER' "$f" 2>/dev/null || true) ;;
    *) count=$(grep -Fic 'VALIDATION_SECRET_MARKER' "$f" 2>/dev/null || true) ;;
  esac
  printf '%s: %s\n' "$(basename "$f")" "${count:-0}"
done

echo
echo "LOG_CONTENT_DISPLAYED=NO"
echo "LOGS_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
