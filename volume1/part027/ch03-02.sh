# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 27 — Chapter 3: Is the Design One in Which the Settings Persist?
# Section: 3.2 The Configuration Document
# Run on: security-core VM 220 (root)
# Script 2 of chapter 3 in this part

curl -sS --cacert /etc/wazuh-indexer/certs/root-ca.pem --cert /etc/wazuh-indexer/certs/admin.pem --key /etc/wazuh-indexer/certs/admin-key.pem 'https://127.0.0.1:9200/.opendistro_security/_doc/audit?filter_path=_index,_id,_version,_seq_no,_primary_term,found'
