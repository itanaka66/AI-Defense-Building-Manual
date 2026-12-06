cd /opt/ai-defense-manager || exit 1

echo "===== INITIALIZE_DATABASE ====="
sed -n '108,130p' app/services/analysis_history.py

echo "===== EXECUTION GATEWAY END ====="
tail -45 app/services/execution_gateway.py

echo "===== TEST FILE END ====="
tail -20 tests/test_execution_gateway.py

echo "===== SERVICE ====="
systemctl is-active ai-defense-manager.service
