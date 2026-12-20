# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 4: Whether the Failures Are Fixed in Place
# Section: 4.1 Verification Results So Far
# Run on: VM 230
# Script 1 of chapter 4 in this part

echo "===== ALL RECORDED FSS VERIFICATION RESULTS ====="

journalctl -u ai-defense-fss-verify.service \
  --no-pager -o cat |
  grep -E '^(FSS_VERIFICATION_START=|FILE=|TAG_OBJECTS=|RESULT=VERIFY_PASS|RESULT=VERIFY_FAIL|VERIFY_PASS_COUNT=|VERIFY_FAIL_COUNT=|FSS_VERIFICATION_STATUS=)' |
  tail -240

echo
echo "===== FSS LOG EXTRACTION COMPLETE ====="
