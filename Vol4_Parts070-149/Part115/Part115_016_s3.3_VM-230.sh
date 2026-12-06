# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm that the production file is unchanged
# Changes: none (read-only)

sha256sum \
  /opt/ai-defense-manager/app/services/execution_gateway.py
