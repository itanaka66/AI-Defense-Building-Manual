# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 7: Comprehensive Tests of DB Failures and Reprocessing
# Section: 7.3 Confirming That Forbidden Elements Are Absent
# Run on: security-core VM 220 (root)
# Script 3 of chapter 7 in this part

python3 -m py_compile /tmp/wazuh-collector-hardening-test.py &&
echo "PASS: Python syntax" &&
grep -nE 'ON CONFLICT|SELECT |UPDATE |DELETE |full_log|password|command' \
  /tmp/wazuh-collector-hardening-test.py || true
