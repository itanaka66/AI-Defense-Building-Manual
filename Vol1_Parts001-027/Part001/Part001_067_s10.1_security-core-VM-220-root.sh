echo "===== Indexer ====="
curl -k -s -o /dev/null -w "HTTP %{http_code}\n" https://127.0.0.1:9200

echo "===== Wazuh API ====="
curl -k -s -o /dev/null -w "HTTP %{http_code}\n" https://127.0.0.1:55000

echo "===== Dashboard ====="
curl -k -s -o /dev/null -w "HTTP %{http_code}\n" https://127.0.0.1
