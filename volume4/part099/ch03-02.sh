# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 99 — Chapter 3: Running the Production Tests in the Shadow Environment
# Section: 3.1 The Defense Policy
# Run on: VM 230
# Script 2 of chapter 3 in this part

set -e

SHADOW=/var/tmp/ai-defense-manager-shadow

install -o root -g ai-defense -m 0640 /dev/null \
  "$SHADOW/tests/__init__.py"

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

suite = unittest.defaultTestLoader.discover(
    start_dir=str(shadow / "tests"),
    pattern="test_defense_policy_agent.py",
    top_level_dir=str(shadow),
)

result = unittest.TextTestRunner(verbosity=2).run(suite)

print("SHADOW_DB:", pathlib.Path(DB_PATH).resolve())
print("TESTS_RUN:", result.testsRun)
print("FAILURES:", len(result.failures))
print("ERRORS:", len(result.errors))
print("DEFENSE_POLICY_TESTS:", "PASS" if result.wasSuccessful() else "FAIL")

sys.exit(0 if result.wasSuccessful() else 1)
PY
