# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 204 — Chapter 2: Sending Read-Only Requests over Production SSH
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c 'import json,subprocess; from app.services.firewall_authorization_transport import _ssh_arguments,SSH_TIMEOUT_SECONDS; request={"action":"lookup","operation_id":"00000000-0000-4000-8000-000000000001","request_digest":"a"*64}; p=subprocess.run(_ssh_arguments(),input=json.dumps(request,separators=(",",":")).encode(),stdout=subprocess.PIPE,stderr=subprocess.PIPE,timeout=SSH_TIMEOUT_SECONDS,check=False,close_fds=True,shell=False); print("returncode:",p.returncode); print("stdout:",p.stdout.decode("utf-8","replace")); print("stderr:",p.stderr.decode("utf-8","replace")[:1000]); raise SystemExit(0 if p.returncode==0 else 1)'
