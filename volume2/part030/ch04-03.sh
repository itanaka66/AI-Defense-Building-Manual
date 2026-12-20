# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 4: Checking the Rotation Processing
# Run on: VM 220
# Script 3 of chapter 4 in this part

grep -n -A45 -B15 'INSERT_SQL\|event_id' /usr/local/lib/wazuh-collector/collector.py | head -120
