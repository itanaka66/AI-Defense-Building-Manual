# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 258 — Chapter 3: Restarting the API
# Run on: VM 230
# Script 2 of chapter 3 in this part

chown root:ai-defense /opt/ai-defense-manager/app/services/execution_gateway.py && chmod 0640 /opt/ai-defense-manager/app/services/execution_gateway.py && stat -c '%A %a %U:%G %n' /opt/ai-defense-manager/app/services/execution_gateway.py && runuser -u ai-defense -- test -r /opt/ai-defense-manager/app/services/execution_gateway.py && echo 'SERVICE_USER_READ_PASS'
