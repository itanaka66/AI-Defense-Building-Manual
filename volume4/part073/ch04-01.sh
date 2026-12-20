# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 4: Applying It to the Relay and Fetching
# Section: 4.1 Differences from the Running Relay
# Run on: VM 220
# Script 1 of chapter 4 in this part

set -euo pipefail
cd /opt/ai-defense-relay

echo "===== 1. RELAY PYTHON SYNTAX CHECK ====="
venv/bin/python -m py_compile relay.py
echo "PYTHON_COMPILE=PASS"

echo
echo "===== 2. RELAY SOURCE HASH ====="
sha256sum relay.py

echo
echo "===== 3. SYSTEMD UNIT AND PROCESS METADATA ====="
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID -p ExecMainStartTimestamp \
  -p NRestarts --no-pager

PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
if [ "$PID" -gt 0 ] && [ -r "/proc/$PID/cmdline" ]; then
  echo "RUNNING_PROCESS_CMDLINE:"
  tr '\0' ' ' < "/proc/$PID/cmdline"
  echo
  echo "RUNNING_PROCESS_START:"
  ps -p "$PID" -o lstart=,etime=
else
  echo "RUNNING_PROCESS_NOT_AVAILABLE"
fi

echo
echo "===== 4. SERVICE JOURNAL: RECENT STATUS ONLY ====="
journalctl -u ai-defense-relay.service -n 12 --no-pager \
  -o short-iso | sed -E \
  's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g'

echo
echo "===== 5. SERVICE STATE ====="
systemctl is-active ai-defense-relay.service

echo
echo "===== READ-ONLY RELAY VALIDATION COMPLETE ====="
