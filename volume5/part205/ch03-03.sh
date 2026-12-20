# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 3: The Test-Only Executor and DB
# Section: 3.2 SSH and sudo Configuration
# Run on: LXC401
# Script 3 of chapter 3 in this part

python3 -c 'from pathlib import Path; p=Path("/etc/ssh/sshd_config"); s=p.read_text(); old="    PermitUserRC no\n    PermitUserEnvironment no\n    ForceCommand /usr/bin/sudo -n /usr/local/libexec/firewall-executor-test/firewall-executor-test\n"; new="    PermitUserRC no\n    ForceCommand /usr/bin/sudo -n /usr/local/libexec/firewall-executor-test/firewall-executor-test\n"; assert s.count(old)==1; p.write_text(s.replace(old,new,1))' && /usr/sbin/sshd -t && visudo -cf /etc/sudoers.d/firewall-executor-test && printf '%s\n' 'SSHD_AND_SUDOERS_VALID'
