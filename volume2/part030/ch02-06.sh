# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 30 — Chapter 2: Fixing the Search
# Section: 2.2 Backup
# Run on: VM 220
# Script 6 of chapter 2 in this part

cp -a /usr/local/lib/wazuh-collector/collector.py /usr/local/lib/wazuh-collector/collector.py.pre-hidden-dir-fix-20261121 && sha256sum /usr/local/lib/wazuh-collector/collector.py /usr/local/lib/wazuh-collector/collector.py.pre-hidden-dir-fix-20261121
