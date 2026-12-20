# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 132 — Chapter 2: Tests for the Request Body Size Limit
# Section: 2.3 Adding Boundary Tests
# Run on: VM 230
# Script 12 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up before adding the invalid Content-Length tests
# Changes: creates 1 new backup file in the shadow

cp -a /var/tmp/ai-defense-manager-shadow/tests/test_request_body_limit.py /var/tmp/ai-defense-manager-shadow/tests/test_request_body_limit.py.pre-invalid-content-length
