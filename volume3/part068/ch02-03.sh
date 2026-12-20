# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 2: Building the Isolated Environment
# Section: 2.3 Files Needed to Run
# Run on: VM 220
# Script 3 of chapter 2 in this part

set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
W=/var/ossec

echo "===== VM220: ISOLATED ANALYSISD RUNTIME DEPENDENCY PREFLIGHT ====="

test "$(id -u)" -eq 0

echo
echo "--- 1. Dynamic libraries required by analysisd ---"
ldd "$W/bin/wazuh-analysisd"

echo
echo "--- 2. Wazuh runtime library locations ---"
find "$W/lib" -maxdepth 2 -type f \
  \( -name '*.so' -o -name '*.so.*' \) \
  -printf '%p\n' | sort

echo
echo "--- 3. Internal configuration files ---"
for f in \
  etc/internal_options.conf \
  etc/local_internal_options.conf
do
  if [ -f "$W/$f" ]; then
    stat -c '%F %U:%G %a %s bytes %n' "$W/$f"
  else
    echo "MISSING: $W/$f"
  fi
done

echo
echo "--- 4. Isolated runtime directory presence ---"
for d in \
  "$ROOT/etc" \
  "$ROOT/bin" \
  "$ROOT/lib" \
  "$ROOT/ruleset" \
  "$ROOT/logs" \
  "$ROOT/queue" \
  "$ROOT/var"
do
  if [ -d "$d" ]; then
    stat -c '%F %U:%G %a %n' "$d"
  else
    echo "MISSING: $d"
  fi
done

echo
echo "--- 5. Key isolated files ---"
for f in \
  "$ROOT/etc/ossec.conf" \
  "$ROOT/etc/rules/local_rules.xml" \
  "$ROOT/etc/decoders/local_decoder.xml" \
  "$ROOT/var/ossec/lib/libwazuhext.so" \
  "$ROOT/lib64/ld-linux-x86-64.so.2"
do
  if [ -e "$f" ]; then
    stat -c '%F %U:%G %a %s bytes %n' "$f"
  else
    echo "MISSING: $f"
  fi
done

echo
echo "RUNTIME_PREFLIGHT_COMPLETE=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
