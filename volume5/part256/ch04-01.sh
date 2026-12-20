# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 4: Running Once in Production
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager && namei -l /opt/ai-defense-manager/app/services/firewall_claim_transport.py && printf '%s\n' '--- TARGET FILES ---' && stat -c '%A %a %U:%G %n' app/cli/firewall_inspect_worker.py app/services/firewall_claim_transport.py app/services/firewall_inspect_evidence.py app/services/firewall_inspect_attempt.py app/services/firewall_inspect_evidence_store.py && printf '%s\n' '--- SERVICE USER ACCESS ---' && runuser -u ai-defense -- test -r app/services/firewall_claim_transport.py; printf 'claim_transport_readable_exit=%s\n' "$?"
