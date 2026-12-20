# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 166 — Chapter 1: Fixing the Sending Process
# Section: 1.2 An Expiry Exception
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_transport.py"); s=p.read_text(); old="class FirewallAuthorizationTransportError(Exception):\n    pass\n"; new=old+"\n\nclass FirewallAuthorizationTokenExpired(FirewallAuthorizationTransportError):\n    pass\n"; assert s.count(old)==1, "class anchor mismatch"; p.write_text(s.replace(old,new,1)); print("Added FirewallAuthorizationTokenExpired")'
