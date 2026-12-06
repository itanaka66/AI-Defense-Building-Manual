if [ -s /root/.ssh/authorized_keys ]; then echo "AUTHORIZED_KEYS_PRESENT"; wc -l < /root/.ssh/authorized_keys; else echo "NO_ROOT_AUTHORIZED_KEYS"; fi
