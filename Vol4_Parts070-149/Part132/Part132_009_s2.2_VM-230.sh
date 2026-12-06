# Run on: ai-defense-manager VM
# Run as: root
# Purpose: back up the shadow's main.py before fixing it
# Changes: creates 1 new backup file in the shadow

cp -a /var/tmp/ai-defense-manager-shadow/app/main.py /var/tmp/ai-defense-manager-shadow/app/main.py.pre-dynamic-body-limit-message
