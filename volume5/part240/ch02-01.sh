# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 240 — Chapter 2: Compatibility Tests
# Run on: VM 230
# Script 1 of chapter 2 in this part

test ! -e /opt/ai-defense-manager/tests/test_firewall_inspect_cross_system.py && echo CROSS_SYSTEM_TEST_PATH_AVAILABLE || echo CROSS_SYSTEM_TEST_PATH_EXISTS
