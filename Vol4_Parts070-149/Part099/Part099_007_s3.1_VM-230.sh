set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

install -d -o root -g ai-defense -m 0750 "$SHADOW/tests"

install -o root -g ai-defense -m 0640 \
  /opt/ai-defense-manager/tests/test_defense_policy_agent.py \
  "$SHADOW/tests/test_defense_policy_agent.py"

echo "===== SHADOW TEST FILE ====="
ls -l "$SHADOW/tests/test_defense_policy_agent.py"

echo
echo "===== SOURCE FILE HASH COMPARISON ====="
sha256sum \
  /opt/ai-defense-manager/tests/test_defense_policy_agent.py \
  "$SHADOW/tests/test_defense_policy_agent.py"
