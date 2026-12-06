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
