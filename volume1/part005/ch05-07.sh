# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 5: Unicode Format Characters and Timestamp Length
# Section: 5.3 Removing Format Characters
# Run on: security-core VM 220 (root)
# Script 7 of chapter 5 in this part

sed -n '1,18p' /tmp/wazuh-collector-hardening-test.py
sed -n '125,155p' /tmp/wazuh-collector-hardening-test.py
python3 -m py_compile /tmp/wazuh-collector-hardening-test.py
