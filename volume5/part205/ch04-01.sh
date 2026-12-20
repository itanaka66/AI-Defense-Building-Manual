# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 4: SSH Keys
# Section: 4.1 Creating a Key on VM 230
# Run on: VM 230
# Script 1 of chapter 4 in this part

sudo -u ai-defense python3 -c 'import os,subprocess; from pathlib import Path; d=Path("/opt/ai-defense-manager/data"); p=d/"firewall-executor-test_ed25519"; assert not p.exists() and not Path(str(p)+".pub").exists(), "TEST KEY ALREADY EXISTS"; os.umask(0o077); r=subprocess.run(["/usr/bin/ssh-keygen","-q","-t","ed25519","-N","","-C","ai-defense-manager-isolated-test","-f",str(p)],check=True); print("PUBLIC_KEY:"); print(Path(str(p)+".pub").read_text().strip()); print("PRIVATE_KEY_MODE:",oct(p.stat().st_mode & 0o777)); print("PUBLIC_KEY_MODE:",oct(Path(str(p)+".pub").stat().st_mode & 0o777))'
