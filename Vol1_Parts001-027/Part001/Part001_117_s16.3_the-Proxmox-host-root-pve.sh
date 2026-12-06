pct exec 109 -- bash -c '
set -e

curl -fsSL https://packages.wazuh.com/key/GPG-KEY-WAZUH \
  | gpg --dearmor -o /usr/share/keyrings/wazuh.gpg

chmod 644 /usr/share/keyrings/wazuh.gpg

echo "deb [signed-by=/usr/share/keyrings/wazuh.gpg] https://packages.wazuh.com/4.x/apt/ stable main" \
  > /etc/apt/sources.list.d/wazuh.list

echo "===== WAZUH REPOSITORY ====="
cat /etc/apt/sources.list.d/wazuh.list

echo "===== GPG KEY ====="
ls -lh /usr/share/keyrings/wazuh.gpg
'
