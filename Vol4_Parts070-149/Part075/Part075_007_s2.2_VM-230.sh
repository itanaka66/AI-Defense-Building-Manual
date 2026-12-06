ROOT=/opt/ai-defense-manager

echo "===== 1. EVENT SANITIZER IMPLEMENTATION ====="
nl -ba "$ROOT/app/services/event_sanitizer.py" | sed -n '1,300p'

echo
echo "===== 2. SANITIZER TESTS ====="
grep -RniE \
  'sanitize_event_summary|sanitize_analysis_text|event_summary|source_ip|destination_ip|agent_name' \
  "$ROOT/tests" --include='*.py' \
  | head -240

echo
echo "===== 3. SECURITY EVENT SCHEMA ====="
nl -ba "$ROOT/app/schemas/security_event.py" | sed -n '1,280p'

echo
echo "===== INSPECTION COMPLETE ====="
