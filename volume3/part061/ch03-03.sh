# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 3: Setting the Size Limit
# Section: 3.3 Checks Before Applying
# Run on: VM 230
# Script 3 of chapter 3 in this part

echo "===== VM230: JOURNALD CONFIGURATION PRE-APPLY AUDIT ====="

echo
echo "--- 1. Current journal usage ---"
journalctl --disk-usage

echo
echo "--- 2. Effective configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^(SystemMaxUse|SystemKeepFree|SystemMaxFileSize)='

echo
echo "--- 3. Configuration file integrity ---"
sha256sum /etc/systemd/journald.conf.d/60-ai-defense-retention.conf
stat -c '%A %U:%G %s %n' \
  /etc/systemd/journald.conf.d/60-ai-defense-retention.conf

echo
echo "--- 4. Journald process state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
