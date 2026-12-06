cat >> /etc/ssh/sshd_config <<'EOF'

# Restricted transfer account for AI Defense Relay
Match User ai-defense-transfer
    ChrootDirectory /srv/ai-defense-transfer
    ForceCommand internal-sftp -d /incoming -u 077
    AuthorizedKeysFile /etc/ssh/authorized_keys/%u
    PubkeyAuthentication yes
    AuthenticationMethods publickey
    PasswordAuthentication no
    KbdInteractiveAuthentication no
    PermitTTY no
    AllowTcpForwarding no
    AllowAgentForwarding no
    X11Forwarding no
    PermitTunnel no
    PermitUserRC no
EOF
