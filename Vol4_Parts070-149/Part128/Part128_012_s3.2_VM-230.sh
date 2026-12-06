# Run on: ai-defense-manager VM
# Run as: root
# Purpose: port the readiness tests to the shadow
# Changes: one test file added to the shadow

cp /opt/ai-defense-manager/tests/test_readiness.py \
   /var/tmp/ai-defense-manager-shadow/tests/test_readiness.py

diff -u /opt/ai-defense-manager/tests/test_readiness.py \
  /var/tmp/ai-defense-manager-shadow/tests/test_readiness.py

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  /var/tmp/ai-defense-manager-shadow/tests/test_readiness.py
