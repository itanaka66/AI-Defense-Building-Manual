# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 3: Testing in the Isolated Environment
# Section: 3.2 Permissions of the Internal Configuration Files
# Run on: VM 220
# Script 3 of chapter 3 in this part

set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED OPTIONS ACCESS TEST ====="

echo
echo "--- 1. Root access ---"
if test -r "$ROOT/etc/internal_options.conf"; then
  echo "ROOT_READ=PASS"
else
  echo "ROOT_READ=FAIL"
fi

echo
echo "--- 2. Wazuh user access ---"
if runuser -u wazuh -- test -r "$ROOT/etc/internal_options.conf"; then
  echo "WAZUH_USER_READ=PASS"
else
  echo "WAZUH_USER_READ=FAIL"
fi

echo
echo "--- 3. Wazuh user directory traversal ---"
for p in "$ROOT" "$ROOT/etc"; do
  if runuser -u wazuh -- test -x "$p"; then
    echo "TRAVERSE_PASS=$p"
  else
    echo "TRAVERSE_FAIL=$p"
  fi
done

echo
echo "--- 4. Confirm file hash and metadata unchanged ---"
sha256sum "$ROOT/etc/internal_options.conf"
stat -c '%A %U:%G %a %n' "$ROOT/etc/internal_options.conf"

echo
echo "PRODUCTION_FILES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
