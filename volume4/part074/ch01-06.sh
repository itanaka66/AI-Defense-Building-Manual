# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 1: Isolating Why There Are 0 Events
# Section: 1.3 The Wazuh Manager Has Stopped
# Run on: VM 220
# Script 6 of chapter 1 in this part

set -euo pipefail

echo "===== 1. WAZUH MANAGER FAILURE DETAILS ====="
systemctl show wazuh-manager.service \
  -p Result -p ExecMainCode -p ExecMainStatus \
  -p ActiveState -p SubState -p InactiveEnterTimestamp \
  -p ExecMainStartTimestamp -p NRestarts --no-pager

echo
echo "===== 2. SYSTEMD STATUS ====="
systemctl status wazuh-manager.service --no-pager -l || true

echo
echo "===== 3. MANAGER JOURNAL: RECENT 100 LINES ====="
journalctl -u wazuh-manager.service -n 100 --no-pager \
  -o short-iso |
  sed -E \
    -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g' \
    -e 's/(password|token|secret)([=: ]+)[^ ]+/\1\2[REDACTED]/Ig'

echo
echo "===== 4. WAZUH LOG ERROR SUMMARY ====="
if [ -r /var/ossec/logs/ossec.log ]; then
  grep -Ei 'error|critical|fatal|failed|invalid|cannot|unable' \
    /var/ossec/logs/ossec.log | tail -60 |
    sed -E \
      -e 's/(password|token|secret)([=: ]+)[^ ]+/\1\2[REDACTED]/Ig' \
      -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g' || true
fi

echo
echo "===== FAILURE DIAGNOSTIC COMPLETE ====="
