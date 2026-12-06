qm guest exec 220 -- bash -c '
echo "===== PSQL VERSION ====="
psql --version

echo
echo "===== HOSTNAME RESOLUTION ====="
getent hosts postgresql.neomedia.mydns.jp || true

echo
echo "===== DATABASE PORT ====="
nc -vz -w 3 192.168.0.151 5432
'
