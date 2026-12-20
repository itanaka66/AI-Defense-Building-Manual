# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 4: Running Once in Production
# Run on: VM 230
# Script 2 of chapter 4 in this part

cd /opt/ai-defense-manager && chown root:ai-defense app/services/firewall_claim_transport.py app/services/firewall_inspect_evidence.py app/services/firewall_inspect_evidence_store.py app/services/firewall_inspect_attempt.py && chmod 640 app/services/firewall_claim_transport.py app/services/firewall_inspect_evidence.py app/services/firewall_inspect_evidence_store.py app/services/firewall_inspect_attempt.py && runuser -u ai-defense -- test -r app/services/firewall_claim_transport.py && runuser -u ai-defense -- test -r app/services/firewall_inspect_evidence.py && runuser -u ai-defense -- test -r app/services/firewall_inspect_evidence_store.py && runuser -u ai-defense -- test -r app/services/firewall_inspect_attempt.py && stat -c '%A %a %U:%G %n' app/services/firewall_claim_transport.py app/services/firewall_inspect_evidence.py app/services/firewall_inspect_evidence_store.py app/services/firewall_inspect_attempt.py
