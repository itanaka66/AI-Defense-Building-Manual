# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 205 — Chapter 1: Taking Backups
# Run on: LXC401
# Script 1 of chapter 1 in this part

cp -a -- /usr/local/libexec/firewall-executor /var/backups/firewall-executor-test/firewall-executor-script && cp -a -- /etc/sudoers.d/firewall-executor /var/backups/firewall-executor-test/sudoers-firewall-executor && cd /var/backups/firewall-executor-test && sha256sum sshd_config firewall-executor firewall-executor-script firewall_authorization_db.py firewall_authorization.py sudoers-firewall-executor > SHA256SUMS && sha256sum -c SHA256SUMS && printf '%s\n' '--- BACKUP METADATA ---' && stat -c '%U:%G %a %s %n' *
