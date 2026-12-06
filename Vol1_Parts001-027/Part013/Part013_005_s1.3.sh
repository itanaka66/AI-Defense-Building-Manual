python3 -c 'import yaml; d=yaml.safe_load(open("/etc/wazuh-indexer/opensearch-security/internal_users.yml")); print("\n".join(k for k,v in d.items() if isinstance(v,dict)))'
