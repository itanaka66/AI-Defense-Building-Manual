# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: check authentication and the approve scope of the production approval-only token
# Changes: none (specifies a non-existent proposal ID)
python3 -c 'import urllib.request,urllib.error,pathlib; t=pathlib.Path("/root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt").read_text().strip(); u="http://127.0.0.1:8000/api/v1/approvals/00000000-0000-4000-8000-000000000001/approve"; req=urllib.request.Request(u,data=b"{}",headers={"Content-Type":"application/json","Authorization":"Bearer "+t},method="POST"); exec("try:\n r=urllib.request.urlopen(req,timeout=10); print(\"STATUS:\",r.status); print(\"BODY:\",r.read().decode())\nexcept urllib.error.HTTPError as e:\n print(\"STATUS:\",e.code); print(\"BODY:\",e.read().decode())")'
