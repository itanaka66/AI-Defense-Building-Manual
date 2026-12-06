# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix read permission on the shadow test file
# Changes: the target file's group changed from root to ai-defense; mode 640 kept

chgrp ai-defense \
  /var/tmp/ai-defense-manager-shadow/tests/test_threat_analysis_agent.py

stat -c '%A %a %U:%G %n' \
  /var/tmp/ai-defense-manager-shadow/tests/test_threat_analysis_agent.py
