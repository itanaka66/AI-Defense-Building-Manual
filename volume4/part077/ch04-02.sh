# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 4: Keeping Approval Reasons in the Audit Log
# Section: 4.1 The Current Audit Log
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. AUDIT LOG TABLE DEFINITION ====="
sed -n '1,115p' app/services/analysis_history.py

echo
echo "===== 2. DATABASE INITIALIZATION ====="
grep -n -A65 -B10 'def initialize_database' app/services/analysis_history.py

echo
echo "===== 3. EVENT SANITIZER ====="
sed -n '1,280p' app/services/event_sanitizer.py

echo
echo "===== 4. APPROVAL API AND SCHEMA CONVENTIONS ====="
grep -RInE 'BaseModel|Field\(.*max_length|model_validator|field_validator' \
    app/api app/schemas --include='*.py' | head -180

echo
echo "===== 5. MIGRATION MECHANISM ====="
find app -maxdepth 4 -type f \
    \( -iname '*migration*' -o -iname '*schema*' \) -print

echo
echo "AUDIT_REASON_COMPATIBILITY_REVIEW_COMPLETE"
