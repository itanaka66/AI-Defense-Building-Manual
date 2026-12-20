# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 201 — Chapter 4: Tests and the Service User
# Run on: VM 230
# Script 3 of chapter 4 in this part

runuser -u ai-defense -- sh -c 'id; for f in /opt/ai-defense-manager/data/ai-defense.db /etc/ai-defense-manager/credentials/firewall-executor_ed25519 /etc/ai-defense-manager/credentials/firewall-executor_known_hosts /etc/ai-defense-manager/credentials/firewall-authorization-ed25519.pem; do if test -r "$f"; then printf "READ_OK %s\n" "$f"; else printf "READ_DENIED %s\n" "$f"; fi; done; if test -w /run/lock; then echo LOCK_DIR_WRITE_OK; else echo LOCK_DIR_WRITE_DENIED; fi; if test -x /opt/ai-defense-manager/venv/bin/python; then echo PYTHON_EXEC_OK; else echo PYTHON_EXEC_DENIED; fi'
