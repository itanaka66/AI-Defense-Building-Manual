# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 99 — Chapter 3: Running the Production Tests in the Shadow Environment
# Section: 3.2 Approval and the Execution Gateway
# Run on: VM 230
# Script 3 of chapter 3 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

install -d -o root -g ai-defense -m 0750 "$SHADOW/tests"

for file in \
  test_approval_integration.py \
  test_execution_gateway.py
do
  install -o root -g ai-defense -m 0640 \
    "/opt/ai-defense-manager/tests/$file" \
    "$SHADOW/tests/$file"
done

echo "===== TEST FILE HASHES ====="
sha256sum \
  /opt/ai-defense-manager/tests/test_approval_integration.py \
  "$SHADOW/tests/test_approval_integration.py" \
  /opt/ai-defense-manager/tests/test_execution_gateway.py \
  "$SHADOW/tests/test_execution_gateway.py"

echo
echo "===== SHADOW APPROVAL AND EXECUTION TESTS ====="
runuser -u ai-defense -- env \
  SHADOW="$SHADOW" \
  PYTHONPATH="$SHADOW" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import pathlib
import sys
import unittest

shadow = pathlib.Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)
sys.path.insert(0, str(shadow))

from app.services.analysis_history import DB_PATH

assert pathlib.Path(DB_PATH).resolve() == (
    shadow / "data" / "ai-defense-shadow.db"
).resolve()

loader = unittest.defaultTestLoader
suite = unittest.TestSuite()

for name in (
    "tests.test_approval_integration",
    "tests.test_execution_gateway",
):
    suite.addTests(loader.loadTestsFromName(name))

result = unittest.TextTestRunner(verbosity=2).run(suite)

print("SHADOW_DB:", pathlib.Path(DB_PATH).resolve())
print("TESTS_RUN:", result.testsRun)
print("FAILURES:", len(result.failures))
print("ERRORS:", len(result.errors))
print("APPROVAL_EXECUTION_TESTS:",
      "PASS" if result.wasSuccessful() else "FAIL")

sys.exit(0 if result.wasSuccessful() else 1)
PY
