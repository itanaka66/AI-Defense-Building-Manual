# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 8: Deploying to Production and a Startup Problem
# Section: 8.3 Placing the Candidate File and Backing Up Production
# Run on: security-core VM 220 (root)
# Script 8 of chapter 8 in this part

cp -a \
  /usr/local/lib/wazuh-collector/collector.py \
  /usr/local/lib/wazuh-collector/collector.py.backup-20261119 &&
sha256sum \
  /usr/local/lib/wazuh-collector/collector.py \
  /usr/local/lib/wazuh-collector/collector.py.backup-20261119
