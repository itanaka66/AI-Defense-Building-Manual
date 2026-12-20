# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 3: VM 230 Settings and Connection Checks
# Section: 3.2 Name Resolution and TLS
# Run on: VM 230
# Script 5 of chapter 3 in this part

echo "===== SMTP STARTTLS CERTIFICATE CHECK ====="
timeout 10 openssl s_client \
  -starttls smtp \
  -connect 192.168.0.155:587 \
  -servername smtp-relay.easywrider.com \
  -verify_hostname smtp-relay.easywrider.com \
  -verify_return_error \
  -CAfile /etc/ssl/certs/ca-certificates.crt \
  </dev/null 2>&1 \
  | grep -E '^(CONNECTED|Verification:|Verify return code:|subject=|issuer=)|verify error|Verification error'
