cat > /etc/netplan/50-cloud-init.yaml <<'EOF'
network:
  version: 2
  ethernets:
    enp6s18:
      addresses:
        - 192.168.0.220/24
      routes:
        - to: default
          via: 192.168.0.1
    enp6s19:
      addresses:
        - 192.168.1.220/24
      dhcp4: false
      dhcp6: false
      accept-ra: false
EOF
