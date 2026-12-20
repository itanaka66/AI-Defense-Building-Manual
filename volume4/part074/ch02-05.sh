# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 2: Investigating the Wazuh API Start Failure
# Section: 2.3 The API Settings and Dependency Packages
# Run on: VM 220
# Script 5 of chapter 2 in this part

set -u

echo "===== 1. WAZUH API VERSION ====="
/var/ossec/bin/wazuh-apid -V

echo
echo "===== 2. PYTHON DEPENDENCY IMPORT CHECK ====="
/var/ossec/framework/python/bin/python3 - <<'PY'
import importlib
import importlib.metadata

packages = [
    ("uvicorn", "uvicorn"),
    ("connexion", "connexion"),
    ("uvloop", "uvloop"),
    ("PyJWT", "jwt"),
    ("psutil", "psutil"),
    ("content-size-limit-asgi", "content_size_limit_asgi"),
]

for distribution, module in packages:
    try:
        importlib.import_module(module)
        try:
            version = importlib.metadata.version(distribution)
        except importlib.metadata.PackageNotFoundError:
            version = "version metadata unavailable"
        print(f"{distribution}: IMPORT_OK ({version})")
    except Exception as exc:
        print(f"{distribution}: IMPORT_FAILED ({type(exc).__name__}: {exc})")
PY

echo
echo "===== 3. API PATH PERMISSIONS ====="
namei -l /var/ossec/api/scripts/wazuh_apid.py
namei -l /var/ossec/logs/api.log
namei -l /var/ossec/var/run

echo
echo "===== 4. API FILE METADATA ====="
stat -c '%n | %F | %U:%G | %a | %s bytes | %y' \
  /var/ossec/api/scripts/wazuh_apid.py \
  /var/ossec/logs/api.log \
  /var/ossec/var/run

echo
echo "===== INSPECTION COMPLETE ====="
