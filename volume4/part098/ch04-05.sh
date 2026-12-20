# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 4: Investigating the Missing Japanese Characters
# Section: 4.3 The Input of the Earlier HTTP Tests
# Run on: VM 230
# Script 5 of chapter 4 in this part

set -e

FIXTURE=/var/tmp/ai-defense-manager-shadow/data/security_analysis_test_fixtures.py

echo "===== HTTP TEST FIXTURE STRING REFERENCES ====="
grep -n -B 5 -A 8 -E \
  '統合テスト|通知提案|REPORT_SUMMARY|summary|SecurityAnalysisOrchestrator' \
  "$FIXTURE" || true

echo
echo "===== REPORT SUMMARY TEST REFERENCES ====="
grep -R -n -B 4 -A 6 \
  --include='test_*.py' \
  -E '統合テスト用通知提案|REPORT_SUMMARY|SecurityReportAgent' \
  /opt/ai-defense-manager/tests || true
