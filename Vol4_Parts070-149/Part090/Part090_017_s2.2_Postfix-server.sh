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
