# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 3: Preparing the Connection on the Wazuh Manager Side
# Section: 3.4 Installing the PostgreSQL Client
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 3 in this part

qm guest exec 220 -- bash -c '
echo "===== PSQL CLIENT ====="
command -v psql || true

echo
echo "===== PSQL VERSION ====="
psql --version 2>/dev/null || true

echo
echo "===== CERTIFICATE READ ACCESS ====="
test -r /etc/ssl/certs/postgresql-server-ca.pem \
  && echo "OK: certificate is readable" \
  || echo "ERROR: certificate is not readable"
'
