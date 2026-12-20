# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 4: Log Destinations and Permissions
# Section: 4.1 Uvicorn Logs
# Run on: VM 230
# Script 1 of chapter 4 in this part

echo "===== VM230: UVICORN LOGGING SECURITY AUDIT ====="

echo
echo "--- 1. Effective ExecStart ---"
systemctl show ai-defense-manager.service \
  -p ExecStart --no-pager

echo
echo "--- 2. Uvicorn process command line ---"
tr '\0' ' ' < /proc/2340/cmdline
echo

echo
echo "--- 3. Service journal configuration ---"
systemctl show ai-defense-manager.service \
  -p StandardOutput -p StandardError \
  -p SyslogIdentifier -p LogRateLimitIntervalUSec \
  -p LogRateLimitBurst --no-pager

echo
echo "--- 4. Recent service log metadata (no message contents) ---"
journalctl -u ai-defense-manager.service -n 30 \
  --no-pager -o json |
python3 -c '
import sys, json
for line in sys.stdin:
    try:
        r = json.loads(line)
        print(
            "PRIORITY=" + str(r.get("PRIORITY", "")),
            "UNIT=" + str(r.get("_SYSTEMD_UNIT", "")),
            "MESSAGE_PRESENT=" + str(bool(r.get("MESSAGE"))),
            "MESSAGE_LENGTH=" + str(len(r.get("MESSAGE", ""))),
        )
    except Exception:
        print("JOURNAL_ENTRY_PARSE=FAILED")
'

echo
echo "--- 5. Journal directory permissions ---"
stat -c '%A %U:%G %n' /var/log/journal /run/log/journal 2>/dev/null || true

echo
echo "READ_ONLY=YES"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
