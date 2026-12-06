grep -R -n -F --exclude='*.pyc' --exclude='*.log' '.acl-inheritance-test' /root /usr/local /etc 2>/dev/null | head -n 40
