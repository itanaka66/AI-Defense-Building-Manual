# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 8: Deploying to Production and a Startup Problem
# Section: 8.1 Final Check of the Difference from Production
# Run on: security-core VM 220 (root)
# Script 3 of chapter 8 in this part

diff -u \
  /usr/local/lib/wazuh-collector/collector.py \
  /tmp/wazuh-collector-hardening-test.py \
  | sed -n '260,480p'
