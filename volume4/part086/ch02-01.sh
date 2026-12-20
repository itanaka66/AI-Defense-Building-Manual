# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 2: The Scheduled CLI and Timer
# Section: 2.1 Not Adding It to an Existing Timer
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== EXISTING CLI MODULES ====="
find app/cli -maxdepth 1 -type f -printf '%f\n' | sort

echo
echo "===== PROJECT SYSTEMD UNITS ====="
systemctl list-unit-files --no-legend \
  | grep -E 'ai-defense-(manager|execution-timeout)' || true

echo
echo "===== EXECUTION TIMEOUT TIMER ====="
systemctl cat ai-defense-execution-timeout.timer 2>/dev/null || true

echo
echo "===== EXECUTION TIMEOUT SERVICE ====="
systemctl cat ai-defense-execution-timeout.service 2>/dev/null || true

echo
echo "===== CLI ENTRY POINT CONFIGURATION ====="
grep -R -n -E 'entry_points|console_scripts|aidm-' pyproject.toml setup.cfg setup.py 2>/dev/null || true

echo
echo "===== LOGGING CONFIGURATION REFERENCES ====="
grep -R -n -E 'logging|getLogger|journald|JournalHandler' app | head -60

echo
echo "===== SCHEDULING INSPECTION COMPLETE ====="
