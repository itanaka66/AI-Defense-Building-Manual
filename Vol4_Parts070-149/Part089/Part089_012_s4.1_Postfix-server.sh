echo "===== TCP 587 CONNECTIVITY ====="
timeout 5 bash -c 'cat < /dev/null > /dev/tcp/192.168.0.155/587' \
  && echo "TCP_587=CONNECTED" \
  || echo "TCP_587=FAILED"

echo
echo "===== SMTP STARTTLS TEST ====="
timeout 10 openssl s_client \
  -starttls smtp \
  -connect 192.168.0.155:587 \
  -servername smtp-relay.easywrider.com \
  -brief </dev/null 2>&1 | tail -20
