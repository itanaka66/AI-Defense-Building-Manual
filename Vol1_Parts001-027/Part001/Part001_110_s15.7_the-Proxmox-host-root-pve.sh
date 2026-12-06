pct exec 105 -- bash -c '
set -e

cp /var/ossec/etc/ossec.conf \
   /var/ossec/etc/ossec.conf.backup-before-manager

sed -i \
  "s|<address>MANAGER_IP</address>|<address>192.168.0.220</address>|" \
  /var/ossec/etc/ossec.conf

echo "===== MANAGER CONFIG ====="
grep -A5 -B2 "<server>" /var/ossec/etc/ossec.conf
'
