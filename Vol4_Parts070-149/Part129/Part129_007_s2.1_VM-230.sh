# Run on: ai-defense-manager VM
# Run as: root
# Purpose: copy the security analysis API tests to the shadow
# Changes: only 1 new shadow test file

cp /opt/ai-defense-manager/tests/test_security_analysis_api.py \
   /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py &&
chgrp ai-defense /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py &&
/opt/ai-defense-manager/venv/bin/python -m py_compile \
   /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py &&
stat -c '%A %U:%G %s %n' \
   /var/tmp/ai-defense-manager-shadow/tests/test_security_analysis_api.py
