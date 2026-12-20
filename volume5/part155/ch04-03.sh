# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 155 — Chapter 4: Putting the Public Key on LXC401
# Section: 4.2 Writing the Public Key
# Run on: LXC401
# Script 3 of chapter 4 in this part

python3 -c 'import os,base64; p="/etc/firewall-executor/authorization-ed25519.pub"; b=base64.b64decode("c1nu5utIxnbQcyE6yY/CMvseSfW3C9YDUkqJ+BZK8hY=",validate=True); assert len(b)==32; fd=os.open(p,os.O_WRONLY|os.O_CREAT|os.O_EXCL,0o600); os.write(fd,b); os.fsync(fd); os.close(fd); print("PUBLIC_KEY_INSTALLED",len(b),"bytes")'
