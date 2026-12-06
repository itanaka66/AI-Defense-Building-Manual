# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check how the authentication dependencies are used in production
# Changes: none (read-only)

grep -R -n --include='*.py' -E 'require_identity|require_verifier_identity|require_verifier|require_scope' /opt/ai-defense-manager/app
