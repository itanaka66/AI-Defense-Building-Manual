# Run on: ai-defense-manager VM
# Run as: root
# Purpose: thoroughly check where the shadow writes to audit_logs
# Changes: none (search only)

grep -R -n -E 'INSERT INTO audit_logs|INSERT OR .*audit_logs|def _audit|CREATE TABLE.*audit_logs' /var/tmp/ai-defense-manager-shadow/app --include='*.py'
