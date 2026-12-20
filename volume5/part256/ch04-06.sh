# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 4: Running Once in Production
# Run on: VM 230
# Script 6 of chapter 4 in this part

cd /opt/ai-defense-manager && chown root:ai-defense app/services/firewall_authorization_transport.py && chmod 640 app/services/firewall_authorization_transport.py && runuser -u ai-defense -- test -r app/services/firewall_authorization_transport.py && stat -c '%A %a %U:%G %n' app/services/firewall_authorization_transport.py
