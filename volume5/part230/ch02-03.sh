# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 230 — Chapter 2: Checking the Service Environment
# Run on: VM 230
# Script 3 of chapter 2 in this part

pid=$(systemctl show ai-defense-manager.service -p MainPID --value); test "$pid" -gt 0 && nsenter -t "$pid" -m -- runuser -u ai-defense -- test -r /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pub && echo "SANDBOX_PUBLIC_KEY_READABLE=YES" || echo "SANDBOX_PUBLIC_KEY_READABLE=NO"
