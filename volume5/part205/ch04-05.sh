# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 4: SSH Keys
# Section: 4.4 Registering the Host Key
# Run on: VM 230
# Script 5 of chapter 4 in this part

sudo -u ai-defense python3 -c 'from pathlib import Path; import subprocess; d=Path("/opt/ai-defense-manager/data"); p=d/"firewall-executor-test_known_hosts"; assert not p.exists(), "TEST KNOWN_HOSTS ALREADY EXISTS"; key="192.168.0.250 ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILi0tCYHbXC0t8920l8Q4P6pjEqiN4XfpBsJuDA9GjeT root@neomedia\n"; p.write_text(key); p.chmod(0o600); r=subprocess.run(["/usr/bin/ssh-keygen","-lf",str(p)],check=True,text=True,capture_output=True); print(r.stdout.strip()); assert "SHA256:puF+bvG91vyOJ1+GSeZ0K6EVug71Dem9BZlQmvDR1aI" in r.stdout, "FINGERPRINT MISMATCH"'
