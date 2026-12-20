# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 4: Running Once in Production
# Run on: VM 230
# Script 4 of chapter 4 in this part

cd /opt/ai-defense-manager && chown root:ai-defense app/services/analysis_history.py && chmod 640 app/services/analysis_history.py && runuser -u ai-defense -- test -r app/services/analysis_history.py && stat -c '%A %a %U:%G %n' app/services/analysis_history.py
