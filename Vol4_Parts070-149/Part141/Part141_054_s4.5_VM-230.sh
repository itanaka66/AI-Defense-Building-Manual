# Run on: ai-defense-manager VM
# Run as: root
# Purpose: Python syntax check of the whole production app
# Changes: none (only cache generation by py_compile)

cd /opt/ai-defense-manager && ./venv/bin/python -m compileall -q app
