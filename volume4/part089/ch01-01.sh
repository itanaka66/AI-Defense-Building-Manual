# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 89 — Chapter 1: Deciding How to Send
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== CONFIGURATION SOURCE ====="
sed -n '1,180p' app/core/config.py

echo
echo "===== EXISTING HTTP SERVICE PATTERN ====="
sed -n '140,215p' app/services/wazuh_relay.py

echo
echo "===== CONFIGURATION TESTS ====="
find tests -maxdepth 1 -type f -name '*config*' -printf '%f\n' | sort

echo
echo "===== ENVIRONMENT FILE METADATA ONLY ====="
for f in .env /etc/ai-defense-manager/credentials; do
  if [ -e "$f" ]; then
    stat -c '%n type=%F mode=%a owner=%U:%G' "$f"
  fi
done

echo
echo "===== PYTEST CONFIGURATION ====="
ls -l pytest.ini pyproject.toml setup.cfg 2>/dev/null
