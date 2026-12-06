# Run on: ai-defense-manager VM
# Run as: root
# Purpose: search for principal_id definitions, assignment history and operational settings
# Changes: none (read-only)

grep -RInI --exclude-dir=venv --exclude-dir=__pycache__ --exclude='*.db' --exclude='*.pyc' -E 'principal_id|principal-id|principal' /opt/ai-defense-manager/app /opt/ai-defense-manager/scripts /etc/ai-defense-manager 2>/dev/null
