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
