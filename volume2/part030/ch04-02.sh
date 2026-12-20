# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 4: Checking the Rotation Processing
# Run on: VM 220
# Script 2 of chapter 4 in this part

grep -n -A75 -B10 '^def save_state\|^def load_state\|^def read_alert_line' /usr/local/lib/wazuh-collector/collector.py
