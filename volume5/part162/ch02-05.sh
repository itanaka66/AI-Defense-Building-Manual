# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 162 — Chapter 2: Building the API
# Section: 2.2 Registering It in the Application
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'from pathlib import Path; p=Path("app/main.py"); s=p.read_text(); old="from app.api.approvals import router as approvals_router\n"; new=old+"from app.api.firewall_authorizations import router as firewall_authorizations_router\n"; assert s.count(old)==1; s=s.replace(old,new); old2="app.include_router(approvals_router)\n"; new2=old2+"app.include_router(firewall_authorizations_router)\n"; assert s.count(old2)==1; p.write_text(s.replace(old2,new2))'
