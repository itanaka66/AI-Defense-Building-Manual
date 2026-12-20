# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 100 — Chapter 1: Investigating the Execution Path
# Run on: VM 230
# Script 1 of chapter 1 in this part

set -e
cd /opt/ai-defense-manager

echo "===== PROJECT FILES RELATED TO EXECUTION ====="
find . -type f \
  -not -path './venv/*' \
  -not -path './.pytest_cache/*' \
  -not -path './__pycache__/*' \
  | grep -Ei 'executor|execution|firewall|block|defense|worker|response' \
  | sort || true

echo
echo "===== CLI ENTRYPOINTS ====="
find app/cli -maxdepth 1 -type f -name '*.py' -print | sort

echo
echo "===== CRON CONFIGURATION REFERENCES ====="
grep -R -n -E \
  'ai-defense|execution|firewall|executor|notification' \
  /etc/cron.d /etc/crontab /var/spool/cron/crontabs 2>/dev/null || true

echo
echo "===== PROJECT EXECUTION FUNCTION REFERENCES ====="
grep -R -n --include='*.py' -E \
  'claim_execution_from_database|start_execution_from_database|finish_execution_from_database|resolve_execution_recovery_from_database' \
  . \
  --exclude-dir=venv \
  --exclude-dir=.pytest_cache || true

echo
echo "===== PROJECT EXTERNAL ACTION REFERENCES ====="
grep -R -n --include='*.py' --include='*.sh' -E \
  'iptables|ip6tables|nftables|firewall-cmd|subprocess|create_subprocess|requests\\.(post|put|delete)|httpx\\.(post|put|delete)' \
  app scripts 2>/dev/null || true
