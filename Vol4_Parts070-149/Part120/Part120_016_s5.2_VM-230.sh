# Run on: ai-defense-manager VM
# Run as: ai-defense
# Purpose: regression check with all shadow tests
# Changes: none (test runs only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover -s tests -v
