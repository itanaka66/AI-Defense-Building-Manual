# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 3: Recovery Plan and Preparation
# Section: 3.2 Backing Up the Collector
# Run on: security-core VM 220 (root)
# Script 1 of chapter 3 in this part

install -d -o root -g root -m 700 /root/wazuh-collector-recovery

cp -a /usr/local/lib/wazuh-collector/collector.py \
  /root/wazuh-collector-recovery/collector.py.before-recovery

sha256sum \
  /usr/local/lib/wazuh-collector/collector.py \
  /root/wazuh-collector-recovery/collector.py.before-recovery

stat -c '%n owner=%U:%G mode=%a size=%s' \
  /root/wazuh-collector-recovery/collector.py.before-recovery
