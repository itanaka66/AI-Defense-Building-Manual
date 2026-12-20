# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 89 — Chapter 4: Checking with TLS
# Section: 4.2 From VM 230
# Run on: VM 230
# Script 2 of chapter 4 in this part

echo "===== EXECUTION HOST ====="
hostname -f
ip -4 -brief address

echo
echo "===== TCP 587 FROM VM230 ====="
timeout 5 bash -c 'cat < /dev/null > /dev/tcp/192.168.0.155/587' \
  && echo "TCP_587=CONNECTED" \
  || echo "TCP_587=FAILED"

echo
echo "===== SMTP STARTTLS FROM VM230 ====="
timeout 10 openssl s_client \
  -starttls smtp \
  -connect 192.168.0.155:587 \
  -servername smtp-relay.easywrider.com \
  -brief </dev/null 2>&1 | tail -15
