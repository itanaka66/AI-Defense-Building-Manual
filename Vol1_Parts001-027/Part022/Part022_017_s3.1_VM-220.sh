awk '/^[^[:space:]#][^:]*:/{name=$1; sub(/:$/,"",name); if(name!="") print name}' /etc/wazuh-indexer/opensearch-security/internal_users.yml
