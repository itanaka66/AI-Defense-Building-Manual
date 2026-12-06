openssl s_client \
  -connect 127.0.0.1:55000 \
  -servername localhost </dev/null 2>/dev/null \
  | openssl x509 -noout -ext subjectAltName
