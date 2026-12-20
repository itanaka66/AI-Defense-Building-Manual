# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 8: Creating the Collector
# Section: 8.4 Creating the State Directory and Program Directory
# Run on: security-core VM 220 (root)
# Script 7 of chapter 8 in this part

install -d \
  -o wazuh-collector \
  -g wazuh-collector \
  -m 700 \
  /var/lib/wazuh-collector

stat -c '%U:%G %a %n' /var/lib/wazuh-collector
