# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 3: Testing in the Isolated Environment
# Section: 3.3 Fixing the Permissions
# Run on: VM 220
# Script 4 of chapter 3 in this part

set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124

echo "===== VM220: ISOLATED OPTIONS PERMISSION CORRECTION ====="

echo
echo "--- 1. Confirm target files ---"
test -f "$ROOT/etc/internal_options.conf"
test -f "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 2. Change isolated group ownership only ---"
chgrp wazuh \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

chmod 640 \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 3. Verify metadata ---"
stat -c '%A %U:%G %a %n' \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 4. Verify Wazuh user read access ---"
runuser -u wazuh -- test -r "$ROOT/etc/internal_options.conf"
runuser -u wazuh -- test -r "$ROOT/etc/local_internal_options.conf"
echo "WAZUH_USER_READ=PASS"

echo
echo "PRODUCTION_FILES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
