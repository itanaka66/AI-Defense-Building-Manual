# Run on: ai-defense-manager VM
# Run as: root
# Purpose: port the AI analysis payload tests to the shadow
# Changes: one test file added to the shadow

cp /opt/ai-defense-manager/tests/test_ai_analysis_payload.py \
   /var/tmp/ai-defense-manager-shadow/tests/test_ai_analysis_payload.py

diff -u /opt/ai-defense-manager/tests/test_ai_analysis_payload.py \
  /var/tmp/ai-defense-manager-shadow/tests/test_ai_analysis_payload.py

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  /var/tmp/ai-defense-manager-shadow/tests/test_ai_analysis_payload.py
