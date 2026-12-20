# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 8: Creating the Collector
# Section: 8.1 Creating the Credential Directory
# Run on: security-core VM 220 (root)
# Script 2 of chapter 8 in this part

echo "===== DATABASE CONNECTION SETTINGS ====="
printf '%s\n' \
  'Host name: postgresql.neomedia.mydns.jp' \
  'Host address: 192.168.0.151' \
  'Port: 5432' \
  'Database: security_workbench' \
  'User: wazuh_collector' \
  'SSL mode: verify-full' \
  'CA certificate: /etc/ssl/certs/postgresql-server-ca.pem'

echo
echo "===== CA CERTIFICATE ====="
stat -c '%U:%G %a %s bytes %n' \
  /etc/ssl/certs/postgresql-server-ca.pem

echo
echo "===== COLLECTOR DIRECTORY ====="
stat -c '%U:%G %a %n' /etc/wazuh-collector
