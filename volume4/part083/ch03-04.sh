# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 3: Building the Watch CLI
# Section: 3.2 Building and Testing It
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1
set -eu

echo "===== 1. FULL TEST SUITE ====="
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
    -s tests -v

echo
echo "===== 2. EXISTING FSS SERVICE UNIT ====="
systemctl cat ai-defense-fss-verify.service

echo
echo "===== 3. EXISTING FSS TIMER UNIT ====="
systemctl cat ai-defense-fss-verify.timer

echo
echo "===== 4. NEW CLI FILE ACCESS ====="
namei -l /opt/ai-defense-manager/app/cli/execution_timeout_monitor.py
runuser -u ai-defense -- test -r \
    /opt/ai-defense-manager/app/cli/execution_timeout_monitor.py \
    && echo "CLI_READ_ACCESS=OK" \
    || echo "CLI_READ_ACCESS=FAILED"

echo
echo "===== 5. API SERVICE STATE ====="
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p MainPID -p NRestarts
