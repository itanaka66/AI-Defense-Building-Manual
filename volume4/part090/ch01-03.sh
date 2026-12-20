# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 90 — Chapter 1: Building the Sending Component and the Worker
# Section: 1.1 Checking the Current Design
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== DEPENDENCY MONITOR CLI ====="
sed -n '1,180p' app/cli/dependency_monitor.py

echo
echo "===== TIMEOUT MONITOR CLI ====="
sed -n '1,160p' app/cli/execution_timeout_monitor.py

echo
echo "===== REQUIREMENTS LOCK ====="
cat requirements.lock

echo
echo "===== TEST COMMAND HISTORY / ENTRY POINTS ====="
grep -R -nE 'unittest discover|python -m unittest|app\.cli|ExecStart=' \
  /etc/systemd/system app tests 2>/dev/null | head -60

echo
echo "===== PYTHON AND SMTP MODULE ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import sys
import smtplib
import ssl
from email.message import EmailMessage
print("Python:", sys.version.split()[0])
print("smtplib:", smtplib.__file__)
print("SSL:", ssl.OPENSSL_VERSION)
print("EmailMessage:", EmailMessage.__module__)
PY
