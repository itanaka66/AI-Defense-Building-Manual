# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 203 — Chapter 4: Running Each Once
# Run on: VM 230
# Script 2 of chapter 4 in this part

systemctl start ai-defense-firewall-authorization-transport.service; rc=$?; printf '\n--- AUTHORIZATION JOURNAL ---\n'; journalctl -u ai-defense-firewall-authorization-transport.service -n 40 --no-pager; printf '\n--- SERVICE RESULT ---\n'; systemctl show ai-defense-firewall-authorization-transport.service -p Result -p ExecMainCode -p ExecMainStatus -p ActiveState; exit "$rc"
