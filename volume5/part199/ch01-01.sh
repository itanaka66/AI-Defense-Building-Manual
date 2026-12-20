# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 199 — Chapter 1: Testing the Current DB Functions
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 - <<'PY'
import importlib.util
import pathlib
import sys

sys.path.insert(0, "/usr/local/libexec")
module_path = pathlib.Path("/usr/local/libexec/firewall_authorization_db.py")
spec = importlib.util.spec_from_file_location("firewall_authorization_db_test", module_path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
print("MODULE_IMPORT_PASS")
print("DB_PATH", module.DB_PATH)
PY
