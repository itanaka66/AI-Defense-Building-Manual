# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 7: Making the State File and inode Handling Strict
# Section: 7.1 The Problems
# Run on: security-core VM 220 (root)
# Script 1 of chapter 7 in this part

grep -n -A65 -B5 -E \
'^(def load_state|def open_initial_file|def run)' \
/tmp/wazuh-collector-hardening-test.py
