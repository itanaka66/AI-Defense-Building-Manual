cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPROVAL SERVICE ====="
sed -n '1,280p' app/services/action_approval.py

echo
echo "===== 2. APPROVAL API ====="
sed -n '1,300p' app/api/approvals.py

echo
echo "===== 3. AUDIT LOG SCHEMA AND WRITES ====="
grep -RInE 'CREATE TABLE.*audit_logs|audit_logs|target_type|target_id|occurred_at|action_approved|action_rejected' \
    app tests --include='*.py' | head -240

echo
echo "===== 4. APPROVAL TESTS ====="
sed -n '1,340p' tests/test_action_approval.py

echo
echo "===== 5. REQUEST REASON / COMMENT PATTERNS ====="
grep -RInE 'reason|comment|justification|description' \
    app/api app/schemas app/services --include='*.py' | head -180

echo
echo "APPROVAL_AUDIT_DESIGN_REVIEW_COMPLETE"
