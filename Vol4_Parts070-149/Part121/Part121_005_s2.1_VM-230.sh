# Run on: ai-defense-manager VM
# Run as: root
# Purpose: review the whole target function and back it up before the change
# Changes: yes (one backup file created in the shadow; source and production unchanged)

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a app/services/execution_gateway.py \
  /var/tmp/execution_gateway.py.before_transaction_refactor

sed -n '1,145p' app/services/execution_gateway.py
