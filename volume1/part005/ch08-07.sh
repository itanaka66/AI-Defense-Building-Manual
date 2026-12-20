# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 8: Deploying to Production and a Startup Problem
# Section: 8.3 Placing the Candidate File and Backing Up Production
# Run on: security-core VM 220 (root)
# Script 7 of chapter 8 in this part

install -o root -g root -m 755 \
  /tmp/wazuh-collector-hardening-test.py \
  /usr/local/lib/wazuh-collector/collector.py.candidate &&
python3 -m py_compile \
  /usr/local/lib/wazuh-collector/collector.py.candidate &&
stat -c '%n | %U:%G | %a | %s bytes' \
  /usr/local/lib/wazuh-collector/collector.py.candidate &&
sha256sum \
  /tmp/wazuh-collector-hardening-test.py \
  /usr/local/lib/wazuh-collector/collector.py.candidate
