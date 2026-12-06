qm guest exec 220 -- bash -c '
echo "===== POSTGRESQL TCP CONNECTIVITY ====="
nc -vz -w 3 192.168.0.151 5432
'
