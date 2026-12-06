pct exec 109 -- bash -c '
echo "===== PYTHON ====="
python3 --version

echo "===== SYSTEMD ====="
systemctl --version | head -n 1

echo "===== FILTER OUTPUT ====="
ls -l /var/log/postgresql-wazuh/
'
