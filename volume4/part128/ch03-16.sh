# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 128 — Chapter 3: Tests That Can Be Moved As Is
# Section: 3.8 The Incident Correlation Agent
# Run on: VM 230
# Script 16 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: port the incident correlation agent tests to the shadow
# Changes: one test file added to the shadow

cp /opt/ai-defense-manager/tests/test_incident_correlation_agent.py \
  /var/tmp/ai-defense-manager-shadow/tests/test_incident_correlation_agent.py

diff -u /opt/ai-defense-manager/tests/test_incident_correlation_agent.py \
  /var/tmp/ai-defense-manager-shadow/tests/test_incident_correlation_agent.py

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  /var/tmp/ai-defense-manager-shadow/tests/test_incident_correlation_agent.py

chgrp ai-defense \
  /var/tmp/ai-defense-manager-shadow/tests/test_incident_correlation_agent.py
