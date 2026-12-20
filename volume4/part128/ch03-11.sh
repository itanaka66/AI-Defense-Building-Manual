# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 128 — Chapter 3: Tests That Can Be Moved As Is
# Section: 3.5 The Threat Analysis Agent
# Run on: VM 230
# Script 11 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: fix read permission on the shadow test file
# Changes: the target file's group changed from root to ai-defense; mode 640 kept

chgrp ai-defense \
  /var/tmp/ai-defense-manager-shadow/tests/test_threat_analysis_agent.py

stat -c '%A %a %U:%G %n' \
  /var/tmp/ai-defense-manager-shadow/tests/test_threat_analysis_agent.py
