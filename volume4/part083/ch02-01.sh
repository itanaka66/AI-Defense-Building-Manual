# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 83 — Chapter 2: Deciding How to Watch
# Section: 2.1 The Current systemd Units and Timers
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXISTING SYSTEMD TIMERS ====="
systemctl list-timers --all --no-pager

echo
echo "===== 2. PROJECT SYSTEMD UNITS ====="
systemctl list-unit-files --type=service --no-pager | grep -Ei 'ai-defense|execution|security' || true
systemctl list-unit-files --type=timer --no-pager | grep -Ei 'ai-defense|execution|security' || true

echo
echo "===== 3. CURRENT SERVICE CONFIGURATION ====="
systemctl cat ai-defense-manager.service

echo
echo "===== 4. CRON CONFIGURATION ====="
for f in /etc/crontab /etc/cron.d/*; do
    [ -f "$f" ] || continue
    echo "--- $f ---"
    sed -n '1,160p' "$f"
done

echo
echo "===== 5. TIMEOUT SETTINGS AND REFERENCES ====="
grep -RInE 'claimed_timeout|executing_timeout|timeout_seconds|expire_stale' \
  app tests \
  --include='*.py' \
  --include='*.toml' \
  --include='*.yaml' \
  --include='*.yml' \
  --include='*.ini' \
  --include='*.env.example' 2>/dev/null || true

echo
echo "===== 6. PROJECT CLI / SCRIPT INVENTORY ====="
find . -maxdepth 3 -type f \
  \( -path './venv/*' -o -path './.pytest_cache/*' \) -prune -o \
  \( -name '*cli*.py' -o -name '*worker*.py' -o -name '*monitor*.py' -o -name '*.sh' \) \
  -type f -print | sort
