# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 4: Running Once in Production
# Run on: VM 230
# Script 5 of chapter 4 in this part

cd /opt/ai-defense-manager && runuser -u ai-defense -- ./venv/bin/python -c 'import app.cli.firewall_inspect_worker; print("WORKER_IMPORT_PASS")'
