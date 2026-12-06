# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add imports of the temporary DB, path and authentication service for HTTP tests
# Changes: only the import section of the shadow test file

sed -i '1i import tempfile\nfrom pathlib import Path\n' /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py
