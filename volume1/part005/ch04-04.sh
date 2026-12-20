# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 4: Failure-Case Tests Using run()
# Section: 4.2 Recovering from a stat() Failure
# Run on: security-core VM 220 (root)
# Script 4 of chapter 4 in this part

grep -n -A45 -B8 \
    'current_stat = ALERT_FILE.stat()' \
    /tmp/wazuh-collector-hardening-test.py
