# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check collecting and importing the production tests
# Changes: none (test bodies are not run)

cd /opt/ai-defense-manager && ./venv/bin/python -m pytest --collect-only -q tests
