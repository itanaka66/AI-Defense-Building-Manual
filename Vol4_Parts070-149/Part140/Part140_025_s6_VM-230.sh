# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check where the authentication functions are called
# Changes: none (read-only)

grep -R -n -E 'verify_token|authenticate_token|require_identity|require_verifier' /opt/ai-defense-manager/app
