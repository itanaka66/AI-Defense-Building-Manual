# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 40 — Chapter 2: Checking the Script and Registering the Units
# Section: 2.1 Syntax and Permissions
# Run on: pve
# Script 1 of chapter 2 in this part

echo "===== SCRIPT CONTENT ====="
nl -ba /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== SHELLCHECK AVAILABILITY ====="
if command -v shellcheck >/dev/null 2>&1; then
  shellcheck /usr/local/sbin/pg-logical-backup.sh
  echo "SHELLCHECK_EXIT=$?"
else
  echo "SHELLCHECK_NOT_INSTALLED"
fi

echo
echo "===== SCRIPT SYNTAX ====="
bash -n /usr/local/sbin/pg-logical-backup.sh
echo "BASH_SYNTAX_EXIT=$?"

echo
echo "===== SCRIPT PERMISSIONS ====="
stat -c '%A %U:%G %n' /usr/local/sbin/pg-logical-backup.sh
