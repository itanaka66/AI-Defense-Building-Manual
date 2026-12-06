# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create a new shadow execution API test file
# Changes: shadow tests/test_execution_api.py only

cd /var/tmp/ai-defense-manager-shadow || exit 1

test ! -e tests/test_execution_api.py || {
  echo "FILE_ALREADY_EXISTS"
  exit 1
}

touch tests/test_execution_api.py
ls -l tests/test_execution_api.py
