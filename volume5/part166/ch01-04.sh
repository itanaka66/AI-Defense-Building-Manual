# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 166 — Chapter 1: Fixing the Sending Process
# Section: 1.3 The Check Just Before SSH
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 -c 'from pathlib import Path; p=Path("app/services/firewall_authorization_transport.py"); s=p.read_text(); old="    ).encode(\"utf-8\")\n\n    try:\n        completed = subprocess.run(\n"; new="    ).encode(\"utf-8\")\n\n    if int(time.time()) >= _token_expiry(token):\n        raise FirewallAuthorizationTokenExpired(\"Authorization token expired before SSH send\")\n\n    try:\n        completed = subprocess.run(\n"; assert s.count(old)==1, "send anchor mismatch"; p.write_text(s.replace(old,new,1)); print("Added pre-SSH expiry check")'
