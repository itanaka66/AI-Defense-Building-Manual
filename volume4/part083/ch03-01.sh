# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 3: Building the Watch CLI
# Section: 3.1 How the Existing CLIs and Tests Are Built
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXISTING CLI STYLE ====="
sed -n '1,280p' app/cli/api_tokens.py

echo
echo "===== 2. CLI SECURITY TEST STYLE ====="
sed -n '1,300p' tests/test_api_token_cli.py

echo
echo "===== 3. EXECUTION TEST FIXTURE ====="
sed -n '1,115p' tests/test_execution_gateway.py

echo
echo "===== 4. DATABASE WRAPPER TESTS ====="
sed -n '300,390p' tests/test_execution_gateway.py

echo
echo "===== 5. PYTHON PROJECT CONFIGURATION ====="
ls -la
for f in pyproject.toml setup.cfg setup.py pytest.ini; do
    if [ -f "$f" ]; then
        echo "--- $f ---"
        sed -n '1,200p' "$f"
    fi
done

echo
echo "===== 6. CURRENT SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
