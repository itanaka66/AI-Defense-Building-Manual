# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 5: The systemd Service
# Section: 5.2 Checks Before Starting
# Run on: security-core VM 220 (root)
# Script 8 of chapter 5 in this part

runuser -u ai-defense-relay -- /opt/ai-defense-relay/venv/bin/python -c 'import sys; print(sys.version); print("PYTHON_EXECUTION_OK")'
