# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 2: Fixing the Search
# Section: 2.3 The Fix
# Run on: VM 220
# Script 8 of chapter 2 in this part

python3 -m py_compile /usr/local/lib/wazuh-collector/collector.py && diff -u /usr/local/lib/wazuh-collector/collector.py.pre-hidden-dir-fix-20261121 /usr/local/lib/wazuh-collector/collector.py
