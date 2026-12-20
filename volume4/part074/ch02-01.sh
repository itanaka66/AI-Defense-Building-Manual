# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 2: Investigating the Wazuh API Start Failure
# Section: 2.1 The API Logs and Processes
# Run on: VM 220
# Script 1 of chapter 2 in this part

set -euo pipefail

echo "===== 1. WAZUH API LOG FILES ====="
find /var/ossec/logs -maxdepth 2 -type f \
  \( -iname '*api*' -o -iname '*wazuh*' \) \
  -printf '%p SIZE=%s MODIFIED=%TY-%Tm-%TdT%TH:%TM:%TS\n' |
  sort

echo
echo "===== 2. WAZUH API PROCESS STATUS ====="
pgrep -a -f 'wazuh-apid|wazuh-authd' || true

echo
echo "===== 3. API PORT STATUS ====="
ss -ltnp | grep -E '(:55000[[:space:]]|State)' || true

echo
echo "===== 4. API LOG RECENT ERRORS ====="
for f in /var/ossec/logs/api.log /var/ossec/logs/api.json; do
  if [ -r "$f" ]; then
    echo "--- $f ---"
    tail -n 80 "$f" |
      strings |
      grep -Ei 'error|critical|fatal|failed|exception|traceback|address already in use|permission denied' |
      tail -n 40 || true
  fi
done

echo
echo "===== 5. API CONFIG FILE METADATA ====="
for f in /var/ossec/api/configuration/api.yaml \
         /var/ossec/api/configuration/api.yaml.default; do
  if [ -e "$f" ]; then
    stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s MODIFIED=%y' "$f"
  fi
done

echo
echo "===== API DIAGNOSTIC COMPLETE ====="
