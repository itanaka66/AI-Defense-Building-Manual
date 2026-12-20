# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 1: Building the Monitoring Components
# Section: 1.1 How Connections Currently Work
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== EXTERNAL DEPENDENCY REFERENCES ====="
grep -RInE \
  'ollama|wazuh|httpx|requests\.|aiohttp|base_url|timeout|connect_timeout|read_timeout' \
  app \
  --include='*.py' \
  --exclude-dir='__pycache__' \
  | grep -E 'ollama|wazuh|httpx|requests\.|aiohttp|base_url|timeout' \
  | grep -Eiv 'token|secret|password|api_key|authorization|bearer' \
  | head -55

echo
echo "===== DEPENDENCY-RELATED MODULES ====="
find app -maxdepth 3 -type f -name '*.py' \
  | grep -Ei 'ollama|wazuh|config|readiness|analysis' \
  | sort

echo
echo "===== INSPECTION COMPLETE ====="
