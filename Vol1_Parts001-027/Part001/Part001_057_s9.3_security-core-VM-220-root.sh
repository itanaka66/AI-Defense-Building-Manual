umask 077
bash /usr/share/wazuh-indexer/plugins/opensearch-security/tools/wazuh-passwords-tool.sh -u admin > /root/admin-password-rotation.log 2>&1

echo "終了コード: $?"
grep -E 'INFO: Updating|backup|Filebeat|WARNING|ERROR' /root/admin-password-rotation.log
