# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 64 — Chapter 1: Restarting journald
# Section: 1.2 Checking After Some Time
# Run on: VM 230
# Script 2 of chapter 1 in this part

echo "===== VM230: FSS POST-RESTART SEALING AUDIT ====="

echo
echo "--- 1. Current time ---"
date --iso-8601=seconds

echo
echo "--- 2. FSS sealing key metadata ---"
stat -c 'owner=%U:%G mode=%a size=%s modified=%y' \
  /var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/fss

echo
echo "--- 3. Current journal header ---"
journalctl --header --file=/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system.journal |
  grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 4. Journal entry timestamps ---"
journalctl -n 5 --no-pager -o short-iso

echo
echo "--- 5. journald runtime health ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
