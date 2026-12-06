runuser -u ai-defense -- test -w /opt/ai-defense-manager/data && echo "SQLITE_DATA_WRITABLE: OK" || echo "SQLITE_DATA_WRITABLE: NG"
