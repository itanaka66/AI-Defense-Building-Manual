# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 2: Investigating the FSS Verification Failures
# Section: 2.1 What Is Failing
# Run on: VM 230
# Script 2 of chapter 2 in this part

echo "===== 1. ALL VERIFICATION FAILURES FROM LAST RUN ====="
journalctl -u ai-defense-fss-verify.service \
  --since "2026-11-27 08:38:00 UTC" \
  --until "2026-11-27 08:39:00 UTC" \
  --no-pager -o cat |
  grep -E -C 3 \
  'VERIFY_FAIL|Tag failed|corruption detected|FAIL:|VERIFY_PASS|VERIFICATION_STATUS'

echo
echo "===== 2. KNOWN CORRUPTED JOURNAL METADATA ====="
TARGET="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system@cabdbc4d8c19454cbbd3fdb007ace125-000000000000880f-0006610c08ff9903.journal"

stat -c '%A %U:%G %s bytes %y %n' "$TARGET"

echo
echo "===== 3. KNOWN CORRUPTED JOURNAL SHA256 ====="
sha256sum "$TARGET"

echo
echo "===== 4. JOURNAL DIRECTORY FILE METADATA ====="
find /var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169 \
  -maxdepth 1 -type f -name 'system@*.journal' \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %f\n' |
  sort

echo
echo "===== 5. INSPECTION COMPLETE ====="
