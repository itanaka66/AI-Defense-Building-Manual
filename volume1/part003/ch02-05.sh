# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 2: Checking the Network and TLS
# Section: 2.3 Checking the TLS Certificate
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 2 in this part

pct exec 109 -- bash -c '
echo "===== CERTIFICATE SAN ====="
openssl x509 \
  -in /etc/ssl/certs/ssl-cert-snakeoil.pem \
  -noout -ext subjectAltName

echo
echo "===== CERTIFICATE FINGERPRINT ====="
openssl x509 \
  -in /etc/ssl/certs/ssl-cert-snakeoil.pem \
  -noout -fingerprint -sha256

echo
echo "===== PRIVATE KEY PERMISSIONS ====="
stat -c "%U:%G %a %n" \
  /etc/ssl/private/ssl-cert-snakeoil.key

echo
echo "===== POSTGRESQL SSL GROUP ====="
id postgres
'
