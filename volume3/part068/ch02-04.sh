# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 68 — Chapter 2: Building the Isolated Environment
# Section: 2.3 Files Needed to Run
# Run on: VM 220
# Script 4 of chapter 2 in this part

set -euo pipefail

ROOT=/tmp/wazuh-rule-validation-20261124
W=/var/ossec

echo "===== VM220: COMPLETE ISOLATED ANALYSISD RUNTIME FILES ====="

echo
echo "--- 1. Install Wazuh runtime library at chroot path ---"
install -D -o root -g root -m 0755 \
  "$W/lib/libwazuhext.so" \
  "$ROOT/lib/libwazuhext.so"

echo
echo "--- 2. Copy internal options files ---"
install -D -o root -g root -m 0640 \
  "$W/etc/internal_options.conf" \
  "$ROOT/etc/internal_options.conf"

install -D -o root -g root -m 0640 \
  "$W/etc/local_internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf"

echo
echo "--- 3. Verify standard shared libraries in chroot ---"
ldd "$W/bin/wazuh-analysisd" |
awk '
  /=> \// {print $3}
  /^[[:space:]]*\// {print $1}
' |
sort -u |
while IFS= read -r lib; do
  case "$lib" in
    /var/ossec/lib/*) continue ;;
  esac
  test -f "$lib"
  install -D -o root -g root -m 0755 "$lib" "$ROOT$lib"
  echo "INSTALLED: $lib"
done

echo
echo "--- 4. Verify isolated runtime files ---"
for f in \
  "$ROOT/lib/libwazuhext.so" \
  "$ROOT/etc/internal_options.conf" \
  "$ROOT/etc/local_internal_options.conf" \
  "$ROOT/lib/x86_64-linux-gnu/librt.so.1" \
  "$ROOT/lib/x86_64-linux-gnu/libc.so.6" \
  "$ROOT/lib64/ld-linux-x86-64.so.2"
do
  if [ -f "$f" ]; then
    stat -c '%U:%G %a %s bytes %n' "$f"
  else
    echo "MISSING: $f"
  fi
done

echo
echo "ISOLATED_RUNTIME_FILES_READY=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
