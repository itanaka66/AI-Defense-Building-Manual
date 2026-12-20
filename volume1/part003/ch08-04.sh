# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 8: Creating the Collector
# Section: 8.2 Creating the Password File (.pgpass)
# Run on: security-core VM 220 (root)
# Script 4 of chapter 8 in this part

stat -c '%U:%G %a %s bytes %n' \
  /etc/wazuh-collector/.pgpass
