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
