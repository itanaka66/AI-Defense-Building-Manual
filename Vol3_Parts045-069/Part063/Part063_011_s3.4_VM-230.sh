echo "===== VM230: RETEST PVE SSH AS ROOT ====="

sudo -H ssh \
    -i /root/.ssh/id_ed25519_pve_fss \
    -o IdentitiesOnly=yes \
    -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    -o UserKnownHostsFile=/root/.ssh/known_hosts \
    -o ConnectTimeout=5 \
    root@192.168.0.240 \
    'printf "PVE_SSH_AUTH=PASS\n"; hostname; id -u'

STATUS=$?

echo
echo "SSH_EXIT_STATUS=$STATUS"
echo "FSS_VERIFICATION_KEY_TRANSFERRED=NO"
echo "REMOTE_FILES_CREATED=NO"
