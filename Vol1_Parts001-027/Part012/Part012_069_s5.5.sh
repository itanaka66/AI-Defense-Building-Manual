curl --cacert /etc/wazuh-indexer/certs/root-ca.pem -sS --max-time 5 -o /dev/null -w 'HTTP_STATUS=%{http_code} TLS_VERIFY=%{ssl_verify_result}\n' https://127.0.0.1:9200/
