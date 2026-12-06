echo | openssl s_client \
  -connect 127.0.0.1:55000 \
  -servername localhost 2>/dev/null \
  | openssl x509 -noout \
      -subject -issuer -dates -fingerprint -sha256
