# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression check by all shadow tests
# Changes: none (test DB and temporary area only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -v
