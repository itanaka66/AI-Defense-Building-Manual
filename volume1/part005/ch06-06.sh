# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 6: Comprehensive Tests of Huge Lines and Rotation
# Section: 6.2 Preparing the Test Environment
# Run on: security-core VM 220 (root)
# Script 6 of chapter 6 in this part

grep -nE '^(def run|def save_state|def open_initial_file|def safe_open_current_alert_file|def read_alert_line|def process_line)' /tmp/wazuh-collector-hardening-test.py
