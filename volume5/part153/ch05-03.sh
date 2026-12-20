# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 153 — Chapter 5: SSH Settings
# Section: 5.2 SSH Restrictions for the Dedicated Account Only
# Run on: LXC401
# Script 3 of chapter 5 in this part

cat >> /etc/ssh/sshd_config <<'EOF'

# Dedicated AI firewall executor
Match User firewall-executor
    AuthorizedKeysFile /var/lib/firewall-executor/.ssh/authorized_keys
    PubkeyAuthentication yes
    PasswordAuthentication no
    KbdInteractiveAuthentication no
    AuthenticationMethods publickey
    PermitTTY no
    AllowTcpForwarding no
    AllowAgentForwarding no
    X11Forwarding no
    PermitTunnel no
    PermitUserEnvironment no
    PermitUserRC no
    ForceCommand /usr/bin/sudo -n /usr/local/libexec/firewall-executor
EOF
