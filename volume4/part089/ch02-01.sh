# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 89 — Chapter 2: Why Postfix Cannot Be Reached
# Section: 2.1 Connecting from VM 230
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== SMTP PORT CONNECTIVITY ====="
for port in 25 465 587; do
  timeout 3 bash -c ":</dev/tcp/192.168.0.155/$port" \
    >/dev/null 2>&1
  rc=$?
  case "$rc" in
    0) echo "192.168.0.155:$port TCP=OPEN" ;;
    *) echo "192.168.0.155:$port TCP=UNAVAILABLE" ;;
  esac
done

echo
echo "===== SMTP GREETING (PORT 25) ====="
timeout 4 bash -c '
  exec 3<>/dev/tcp/192.168.0.155/25
  IFS= read -r -t 3 line <&3
  printf "%s\n" "$line"
' 2>/dev/null | head -3

echo
echo "===== POSTFIX RELATED LOCAL CONFIG (NO SECRETS) ====="
grep -R -nE '^(myhostname|myorigin|mydestination|mynetworks|inet_interfaces|smtpd_tls_security_level|smtpd_sasl_auth_enable|relayhost)[[:space:]]*=' \
  /etc/postfix/main.cf 2>/dev/null \
  | sed -E 's/^(mynetworks|relayhost)=.*/\1=<configured>/' \
  | head -30
