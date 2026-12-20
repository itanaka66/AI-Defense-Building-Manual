# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 3: Preparing the Connection on the Wazuh Manager Side
# Section: 3.3 Placing It as a Dedicated Trusted Certificate
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 3 in this part

qm guest exec 220 -- bash -c '
set -e

install -o root -g root -m 0644 \
  /tmp/postgresql-server-ca.pem \
  /etc/ssl/certs/postgresql-server-ca.pem

echo "===== CERTIFICATE FILE ====="
stat -c "%U:%G %a %s %n" \
  /etc/ssl/certs/postgresql-server-ca.pem

echo
echo "===== TRUST VALIDATION ====="
openssl verify \
  -CAfile /etc/ssl/certs/postgresql-server-ca.pem \
  /etc/ssl/certs/postgresql-server-ca.pem

echo
echo "===== HOSTNAME VALIDATION ====="
openssl x509 \
  -in /etc/ssl/certs/postgresql-server-ca.pem \
  -noout -checkhost postgresql.neomedia.mydns.jp
'
