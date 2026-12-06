set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== TEST FILE: FIXTURES AND REJECTION TESTS ====="
sed -n '1,210p' tests/test_analysis_history_policy.py

echo
echo "===== TEST FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  tests/test_analysis_history_policy.py
