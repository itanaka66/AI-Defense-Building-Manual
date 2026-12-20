# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 4: Building It into the Reading Loop
# Section: 4.1 Checking and Backing Up the Loop Before the Change
# Run on: security-core VM 220 (root)
# Script 4 of chapter 4 in this part

grep -nE '^(def run|if __name__|POLL_INTERVAL|MAX_ALERT_LINE_BYTES|READ_CHUNK_BYTES)' \
  /tmp/wazuh-collector-hardening-test.py
