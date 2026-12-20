# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 2: Checking the Network and TLS
# Section: 2.3 Checking the TLS Certificate
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 2 in this part

pct exec 109 -- bash -c '
set -e

echo "===== TLS CONFIGURATION ====="

runuser -u postgres -- psql -X -P pager=off -c "
SELECT name, setting
FROM pg_settings
WHERE name IN (
    '\''ssl'\'',
    '\''ssl_cert_file'\'',
    '\''ssl_key_file'\'',
    '\''ssl_ca_file'\'',
    '\''data_directory'\''
)
ORDER BY name;
"

echo
echo "===== SERVER CERTIFICATE ====="

CERT=$(runuser -u postgres -- psql -X -Atc "SHOW ssl_cert_file;")
DATA=$(runuser -u postgres -- psql -X -Atc "SHOW data_directory;")

case "$CERT" in
    /*) CERT_PATH="$CERT" ;;
    *) CERT_PATH="$DATA/$CERT" ;;
esac

if [ -f "$CERT_PATH" ]; then
    stat -c "%U:%G %a %n" "$CERT_PATH"
    openssl x509 -in "$CERT_PATH" -noout -subject -issuer -dates
else
    echo "Certificate file not found: $CERT_PATH"
fi
'
