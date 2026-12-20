# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 202 — Chapter 1: Failure Judgment in the Authorization Command
# Section: 1.1 Tests
# Run on: VM 230
# Script 5 of chapter 1 in this part

cd /opt/ai-defense-manager; printf '%s\n' '--- SOURCE BACKUP HASH ---'; sha256sum app/cli/firewall_authorization_transport.py backups/authorization-cli-fail-closed-20261216/firewall_authorization_transport.py; printf '\n%s\n' '--- TEST BACKUP HASH ---'; sha256sum tests/test_firewall_authorization_transport_cli.py backups/authorization-cli-fail-closed-20261216/test_firewall_authorization_transport_cli.py.pre-argv-fix; printf '\n%s\n' '--- TIMER ACTIVE STATES ---'; systemctl is-active ai-defense-firewall-authorization-transport.timer ai-defense-firewall-claim-transport.timer; printf '\n%s\n' '--- SERVICE ACTIVE STATES ---'; systemctl is-active ai-defense-firewall-authorization-transport.service ai-defense-firewall-claim-transport.service; printf '\n%s\n' '--- UNIT VERIFICATION ---'; systemd-analyze verify /etc/systemd/system/ai-defense-firewall-authorization-transport.service /etc/systemd/system/ai-defense-firewall-authorization-transport.timer /etc/systemd/system/ai-defense-firewall-claim-transport.service /etc/systemd/system/ai-defense-firewall-claim-transport.timer; printf 'VERIFY_EXIT=%s\n' "$?"
