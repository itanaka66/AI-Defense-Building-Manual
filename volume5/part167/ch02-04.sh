# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 167 — Chapter 2: systemd Units
# Section: 2.3 Argument Validation and the Lock
# Run on: VM 230
# Script 4 of chapter 2 in this part

runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -c 'import fcntl, pathlib; p=pathlib.Path("/run/lock/ai-defense-firewall-authorization-transport.lock"); f=p.open("a"); fcntl.flock(f.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB); print("LOCK_OK"); f.close(); p.unlink()'
