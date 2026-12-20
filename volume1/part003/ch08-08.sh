# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 8: Creating the Collector
# Section: 8.4 Creating the State Directory and Program Directory
# Run on: security-core VM 220 (root)
# Script 8 of chapter 8 in this part

install -d \
  -o root \
  -g root \
  -m 755 \
  /usr/local/lib/wazuh-collector

stat -c '%U:%G %a %n' /usr/local/lib/wazuh-collector
