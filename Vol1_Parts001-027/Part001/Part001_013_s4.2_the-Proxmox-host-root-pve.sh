openssl s_client \
  -connect releases.ubuntu.com:443 \
  -servername releases.ubuntu.com \
  </dev/null 2>/dev/null |
openssl x509 -noout -subject -ext subjectAltName
