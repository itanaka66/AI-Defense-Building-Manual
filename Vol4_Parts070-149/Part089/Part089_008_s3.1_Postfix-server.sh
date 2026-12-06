set -e

FILE=/etc/network/interfaces
BACKUP="/etc/network/interfaces.bak-$(date +%Y%m%d-%H%M%S)"

echo "===== BACKUP ====="
cp -a "$FILE" "$BACKUP"
echo "BACKUP_CREATED=$BACKUP"

echo
echo "===== REMOVE INVALID IPV6 STANZA ====="
sed -i '/^iface eth0 inet6 auto$/d' "$FILE"

echo
echo "===== UPDATED CONFIGURATION ====="
cat "$FILE"

echo
echo "===== IFUPDOWN2 CONFIGURATION CHECK ====="
ifquery --list
ifquery eth0

echo
echo "===== IPV4 ADDRESS STILL PRESENT ====="
ip -4 -brief address show dev eth0

echo
echo "===== IPV6 ADDRESS STILL PRESENT ====="
ip -6 -brief address show dev eth0
