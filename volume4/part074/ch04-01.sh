# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 4: Restarting the Wazuh Manager
# Section: 4.1 Trying the API on Its Own
# Run on: VM 220
# Script 1 of chapter 4 in this part

echo "===== 1. PRECHECK: API PROCESS ====="
if pgrep -x wazuh-apid >/dev/null 2>&1; then
    echo "ABORT: wazuh-apid process already exists"
    pgrep -a -x wazuh-apid
    exit 0
fi

echo
echo "===== 2. PRECHECK: API PORT 55000 ====="
if ss -lntp 2>/dev/null | grep -q ':55000[[:space:]]'; then
    echo "ABORT: port 55000 is already occupied"
    ss -lntp 2>/dev/null | grep ':55000[[:space:]]'
    exit 0
fi

echo "PRECHECK=PASS"

echo
echo "===== 3. FOREGROUND API DIAGNOSTIC (MAX 30 SECONDS) ====="
timeout --signal=TERM --kill-after=5s 30s \
    /var/ossec/bin/wazuh-apid -f 2>&1
RC=$?
echo "API_DIAGNOSTIC_EXIT=$RC"

echo
echo "===== 4. POSTCHECK: API PROCESS ====="
pgrep -a -x wazuh-apid || echo "NO wazuh-apid PROCESS"

echo
echo "===== 5. POSTCHECK: API PORT ====="
ss -lntp 2>/dev/null | grep ':55000[[:space:]]' || echo "PORT 55000 NOT LISTENING"

echo
echo "===== 6. API PID FILE METADATA ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -name 'wazuh-apid*.pid' \
  -printf '%f owner=%u:%g mode=%m size=%s modified=%TY-%Tm-%TdT%TH:%TM:%TS\n' \
  2>/dev/null

echo
echo "===== DIAGNOSTIC COMPLETE ====="
