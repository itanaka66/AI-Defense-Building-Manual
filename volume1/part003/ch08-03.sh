# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 8: Creating the Collector
# Section: 8.2 Creating the Password File (.pgpass)
# Run on: security-core VM 220 (root)
# Script 3 of chapter 8 in this part

sudo -u wazuh-collector bash -c '
set -eu
umask 077
read -rsp "PostgreSQL wazuh_collector password: " PGPASS
echo
read -rsp "Confirm password: " PGPASS2
echo

if [ "$PGPASS" != "$PGPASS2" ]; then
    echo "ERROR: passwords do not match"
    exit 1
fi

case "$PGPASS" in
  *:*)
    echo "ERROR: password contains a colon; stop and use an escaped .pgpass entry"
    exit 1
    ;;
esac

printf "%s\n" "postgresql.neomedia.mydns.jp:5432:security_workbench:wazuh_collector:$PGPASS" \
  > /etc/wazuh-collector/.pgpass

unset PGPASS PGPASS2
chmod 600 /etc/wazuh-collector/.pgpass
'
