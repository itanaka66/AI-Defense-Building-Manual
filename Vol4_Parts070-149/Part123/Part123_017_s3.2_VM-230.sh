# Run on: ai-defense-manager VM
# Run as: root
# Purpose: regression tests of the whole shadow
# Changes: none (test run only; production not touched)

cd /var/tmp/ai-defense-manager-shadow || exit 1

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests \
  -v
