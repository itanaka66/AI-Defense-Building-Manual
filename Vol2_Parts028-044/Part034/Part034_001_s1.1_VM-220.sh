echo "===== WAZUH RELATED SERVICES ====="
systemctl list-units --type=service --all --no-pager | grep -Ei 'wazuh|opensearch|indexer|filebeat|dashboard'

echo "===== INSTALLED WAZUH PACKAGES ====="
dpkg-query -W -f='${Package} ${Status} ${Version}\n' 2>/dev/null | grep -Ei 'wazuh|opensearch|filebeat'

echo "===== FILESYSTEM USAGE ====="
df -hT

echo "===== MEMORY ====="
free -h
