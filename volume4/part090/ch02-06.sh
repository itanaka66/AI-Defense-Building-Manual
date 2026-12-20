# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 2: Setting Up Postfix Authentication
# Section: 2.2 The Sender Address and the Authentication User
# Run on: Postfix server
# Script 6 of chapter 2 in this part

echo "===== SENDER LOGIN MAP ====="
cat /etc/postfix/sender_login

echo
echo "===== RELAY CONFIGURATION (HOST ONLY) ====="
postconf -h relayhost | sed -E 's#(://)?[^/@ ]+:[^/@ ]+@#\1[credentials-hidden]@#g'

echo
echo "===== TRANSPORT AND GENERIC MAPS ====="
postconf -h sender_canonical_maps
postconf -h smtp_generic_maps
postconf -h relay_transport
postconf -h default_transport

echo
echo "===== OUTBOUND SMTP TLS POLICY ====="
postconf -h smtp_tls_security_level
