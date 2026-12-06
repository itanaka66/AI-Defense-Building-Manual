# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check fixed DB path references in all tests
# Changes: none

grep -R -n --include='*.py' -E '(/opt/ai-defense-manager/data/ai-defense\.db|DB_PATH\s*=|patch\.object\(.*DB_PATH|patch\(.*DB_PATH)' /opt/ai-defense-manager/tests
