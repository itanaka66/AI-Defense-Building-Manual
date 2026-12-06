echo "===== POSTFIX SERVICE ====="
systemctl is-active postfix
systemctl status postfix --no-pager -l | head -25

echo
echo "===== SMTP LISTEN SOCKETS ====="
ss -lntp | grep -E ':(25|465|587)\b' || true

echo
echo "===== POSTFIX CONFIGURATION ====="
postconf -n 2>/dev/null | grep -E \
'^(myhostname|myorigin|mydestination|mynetworks|inet_interfaces|inet_protocols|smtpd_tls_security_level|smtpd_sasl_auth_enable|submission|smtps|relayhost)[[:space:]]*=' \
| sed -E 's/^(mynetworks|relayhost)[[:space:]]*=.*/\1 = <configured>/'

echo
echo "===== HOST IP ADDRESSES ====="
ip -brief address
