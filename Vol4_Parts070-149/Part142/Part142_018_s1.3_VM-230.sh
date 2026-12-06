# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check calls to DB initialization and startup processing in tests
# Changes: none

grep -R -n --include='test_*.py' -E 'initialize_database|initialize_api_token_store|startup\(|lifespan|ai-defense\.db' /opt/ai-defense-manager/tests
